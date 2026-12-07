#!/usr/bin/env python3
"""
SpeedTranslate — Ultra-low-latency streaming translator for 100+ languages
powered by Apple MLX Whisper + offline Argos Translate + fast cloud fallback.
"""

import os
os.environ.setdefault("HF_HUB_DISABLE_XET", "1")
import argparse
from collections import OrderedDict
import json
import socket
import sys
import threading
import time
import numpy as np
import requests
import mlx_whisper

SAMPLE_RATE = 16000
FRAME_SAMPLES = 1600  # 100ms per frame
FRAME_BYTES = FRAME_SAMPLES * 4  # float32

HALLUCINATION_EXACT = {
    "", "thank you", "thank you.", "thanks for watching", "thanks for watching.",
    "thanks for watching!", "thank you for watching", "thank you for watching.",
    "bye", "bye.", "you", "you.", "the", "the.", "a", "i", "uh", "um",
    "by", "mbc", "sous-titres réalisés par la communauté d'amara.org",
    "subtitles by the amara.org community", "amara.org",
    "谢谢", "谢谢。", "谢谢观看", "谢谢观看。", "感谢收看",
}


class LRUCache:
    def __init__(self, capacity: int = 2048):
        self.cache: OrderedDict[tuple[str, str, str], str] = OrderedDict()
        self.capacity = capacity
        self.lock = threading.Lock()

    def get(self, key: tuple[str, str, str]) -> str | None:
        with self.lock:
            if key not in self.cache:
                return None
            self.cache.move_to_end(key)
            return self.cache[key]

    def put(self, key: tuple[str, str, str], val: str) -> None:
        with self.lock:
            self.cache[key] = val
            self.cache.move_to_end(key)
            if len(self.cache) > self.capacity:
                self.cache.popitem(last=False)


class MultiTranslator:
    def __init__(self):
        self.session = requests.Session()
        self.session.headers.update({
            "User-Agent": "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36"
        })
        self.cache = LRUCache(2048)
        self._argos_loaded = False
        self._argos_translate = None

    def _try_argos(self, text: str, src: str, tgt: str) -> str | None:
        try:
            if not self._argos_loaded:
                import argostranslate.translate
                self._argos_translate = argostranslate.translate
                self._argos_loaded = True
            installed = self._argos_translate.get_installed_languages()
            from_lang = next((l for l in installed if l.code == src), None)
            to_lang = next((l for l in installed if l.code == tgt), None)
            if from_lang and to_lang:
                translation = from_lang.get_translation(to_lang)
                if translation:
                    return translation.translate(text)
        except Exception:
            pass
        return None

    def translate(self, text: str, src_lang: str, tgt_lang: str) -> str:
        text = text.strip()
        if not text or src_lang == tgt_lang:
            return text

        sl = {"zh": "zh-CN", "yue": "zh-TW", "jw": "jv"}.get(src_lang, src_lang)
        tl = {"zh": "zh-CN"}.get(tgt_lang, tgt_lang)

        key = (text, sl, tl)
        cached = self.cache.get(key)
        if cached is not None:
            return cached

        # 1. Try offline Argos Translate pack if installed
        argos_src = "zh" if sl.startswith("zh") else sl
        argos_tgt = "zh" if tl.startswith("zh") else tl
        offline = self._try_argos(text, argos_src, argos_tgt)
        if offline:
            self.cache.put(key, offline)
            return offline

        # 2. Fast connection-pooled fallback (supports Sinhala 'si' and 100+ languages)
        try:
            resp = self.session.get(
                "https://translate.googleapis.com/translate_a/single",
                params={"client": "gtx", "sl": sl, "tl": tl, "dt": "t", "q": text},
                timeout=1.5,
            )
            if resp.status_code == 200:
                data = resp.json()
                translated = "".join(seg[0] for seg in data[0] if seg and seg[0]).strip()
                if translated:
                    self.cache.put(key, translated)
                    return translated
        except Exception:
            pass

        return text


def emit(obj: dict) -> None:
    sys.stdout.write(json.dumps(obj, ensure_ascii=False) + "\n")
    sys.stdout.flush()


def is_hallucination(text: str, segments: list[dict]) -> bool:
    cleaned = text.strip().lower()
    if cleaned in HALLUCINATION_EXACT:
        return True
    if len(cleaned) <= 1 and not any("\u0d80" <= c <= "\u0dff" or "\u4e00" <= c <= "\u9fff" for c in cleaned):
        return True
    if segments:
        avg_no_speech = sum(s.get("no_speech_prob", 0.0) for s in segments) / len(segments)
        if avg_no_speech > 0.72:
            return True
        avg_comp = sum(s.get("compression_ratio", 1.0) for s in segments) / len(segments)
        if avg_comp > 2.5:
            return True
    return False


class StreamingEngine:
    def __init__(self, model_repo: str, source_lang: str, target_lang: str, vad_threshold: float):
        self.model_repo = model_repo
        self.source_lang = source_lang
        self.target_lang = target_lang
        self.vad_threshold = vad_threshold
        self.paused = False
        self.running = True

        self.translator = MultiTranslator()
        self.lock = threading.Lock()
        self.speech_chunks: list[np.ndarray] = []
        self.silence_frames = 0
        self.last_infer_time = 0.0
        self.dirty = False
        self.needs_final = False
        self.last_emitted_text = ""
        self.last_committed_prompt = ""

        self.update_interval = 0.55
        self.min_speech_samples = int(0.45 * SAMPLE_RATE)
        self.silence_commit_frames = 14  # 1.4s pause commits full sentence
        self.max_speech_samples = int(9.0 * SAMPLE_RATE)
        self.overlap_samples = int(1.2 * SAMPLE_RATE)

    def warmup(self):
        emit({"type": "status", "status": "loading", "message": f"Loading {self.model_repo.split('/')[-1]} on Apple M5..."})
        silence = np.zeros(SAMPLE_RATE // 2, dtype=np.float32)
        mlx_whisper.transcribe(silence, path_or_hf_repo=self.model_repo, task="translate")
        emit({"type": "status", "status": "ready", "message": "Listening to stream..."})

    def push_audio_frame(self, frame: np.ndarray):
        if self.paused:
            return
        rms = float(np.sqrt(np.mean(frame * frame)))
        is_speech = rms > self.vad_threshold
        emit({"type": "level", "rms": round(rms, 4)})

        with self.lock:
            total_samples = sum(len(c) for c in self.speech_chunks)
            if is_speech:
                self.speech_chunks.append(frame)
                self.silence_frames = 0
                self.dirty = True
                if total_samples + len(frame) >= self.max_speech_samples:
                    self.needs_final = True
            else:
                if total_samples > 0:
                    if self.silence_frames < self.silence_commit_frames:
                        self.speech_chunks.append(frame)
                    self.silence_frames += 1
                    if self.silence_frames >= self.silence_commit_frames:
                        self.needs_final = True

    def inference_loop(self):
        while self.running:
            time.sleep(0.04)
            if self.paused:
                continue

            audio_snapshot = None
            is_final = False
            now = time.time()

            with self.lock:
                total_samples = sum(len(c) for c in self.speech_chunks)
                if total_samples == 0:
                    continue

                if self.needs_final:
                    audio_snapshot = np.concatenate(self.speech_chunks)
                    if total_samples >= self.max_speech_samples:
                        self.speech_chunks = [audio_snapshot[-self.overlap_samples:]]
                    else:
                        self.speech_chunks.clear()
                    self.silence_frames = 0
                    self.dirty = False
                    self.needs_final = False
                    is_final = True
                elif self.dirty and total_samples >= self.min_speech_samples and (now - self.last_infer_time) >= self.update_interval:
                    audio_snapshot = np.concatenate(self.speech_chunks)
                    self.dirty = False
                    is_final = False

            if audio_snapshot is None:
                continue

            self.last_infer_time = time.time()
            t0 = time.time()

            try:
                lang_arg = None if self.source_lang == "auto" else self.source_lang

                # Fast path: translating into English uses Whisper native direct translation (0 network)
                if self.target_lang == "en" and self.source_lang != "en":
                    task_arg = "translate"
                else:
                    task_arg = "transcribe"

                result = mlx_whisper.transcribe(
                    audio_snapshot,
                    path_or_hf_repo=self.model_repo,
                    language=lang_arg,
                    task=task_arg,
                    initial_prompt=self.last_committed_prompt or None if task_arg == "translate" else None,
                    condition_on_previous_text=False,
                    fp16=True,
                )

                raw_text = (result.get("text") or "").strip()
                detected_lang = result.get("language") or (self.source_lang if self.source_lang != "auto" else "zh")
                segments = result.get("segments") or []

                if not raw_text or is_hallucination(raw_text, segments):
                    if is_final:
                        self.last_emitted_text = ""
                    continue

                if task_arg == "translate":
                    out_text = raw_text
                else:
                    if detected_lang == self.target_lang:
                        out_text = raw_text
                    else:
                        out_text = self.translator.translate(raw_text, src_lang=detected_lang, tgt_lang=self.target_lang)

                latency_ms = int((time.time() - t0) * 1000)

                if out_text and (out_text != self.last_emitted_text or is_final):
                    if is_final:
                        self.last_committed_prompt = out_text[-100:]
                        self.last_emitted_text = ""
                    else:
                        self.last_emitted_text = out_text

                    emit({
                        "type": "caption",
                        "is_final": is_final,
                        "en": out_text,
                        "src": raw_text if raw_text != out_text else "",
                        "lang": detected_lang,
                        "target": self.target_lang,
                        "latency_ms": latency_ms,
                    })
            except Exception as e:
                emit({"type": "status", "status": "error", "message": str(e)})


def read_exact(recv_fn, nbytes: int) -> bytes | None:
    buf = bytearray()
    while len(buf) < nbytes:
        chunk = recv_fn(nbytes - len(buf))
        if not chunk:
            return None
        buf.extend(chunk)
    return bytes(buf)


def control_stdin_loop(engine: StreamingEngine):
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            cmd = json.loads(line)
            action = cmd.get("cmd")
            if action == "set_config":
                if "source_lang" in cmd:
                    engine.source_lang = cmd["source_lang"]
                if "target_lang" in cmd:
                    engine.target_lang = cmd["target_lang"]
                if "vad_threshold" in cmd:
                    engine.vad_threshold = float(cmd["vad_threshold"])
                if "update_interval" in cmd:
                    engine.update_interval = float(cmd["update_interval"])
            elif action == "pause":
                engine.paused = True
                with engine.lock:
                    engine.speech_chunks.clear()
            elif action == "resume":
                engine.paused = False
            elif action == "reset":
                with engine.lock:
                    engine.speech_chunks.clear()
                    engine.silence_frames = 0
                    engine.last_committed_prompt = ""
            elif action == "quit":
                engine.running = False
                break
        except Exception:
            pass


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", default="mlx-community/whisper-medium-mlx")
    parser.add_argument("--source", default="auto")
    parser.add_argument("--target", default="en")
    parser.add_argument("--vad", type=float, default=0.005)
    parser.add_argument("--audio-socket", default="", help="Unix domain socket path for audio PCM stream")
    args = parser.parse_args()

    engine = StreamingEngine(
        model_repo=args.model,
        source_lang=args.source,
        target_lang=args.target,
        vad_threshold=args.vad,
    )
    engine.warmup()

    infer_thread = threading.Thread(target=engine.inference_loop, daemon=True)
    infer_thread.start()

    if args.audio_socket:
        ctrl_thread = threading.Thread(target=control_stdin_loop, args=(engine,), daemon=True)
        ctrl_thread.start()

        if os.path.exists(args.audio_socket):
            os.unlink(args.audio_socket)
        srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        srv.bind(args.audio_socket)
        srv.listen(1)
        emit({"type": "status", "status": "socket_ready", "socket": args.audio_socket})
        conn, _ = srv.accept()
        try:
            while engine.running:
                raw = read_exact(conn.recv, FRAME_BYTES)
                if raw is None:
                    break
                frame = np.frombuffer(raw, dtype=np.float32)
                engine.push_audio_frame(frame)
        finally:
            conn.close()
            srv.close()
            if os.path.exists(args.audio_socket):
                os.unlink(args.audio_socket)
    else:
        while engine.running:
            raw = sys.stdin.buffer.read(FRAME_BYTES)
            if not raw or len(raw) < FRAME_BYTES:
                break
            frame = np.frombuffer(raw, dtype=np.float32)
            engine.push_audio_frame(frame)


if __name__ == "__main__":
    main()
