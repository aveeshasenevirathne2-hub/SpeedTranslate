#!/usr/bin/env python3
"""
Language & Offline Model Pack Manager for SpeedTranslate.
Supports checking cached Whisper models and downloading Argos Translate offline packs.
"""

import os
os.environ.setdefault("HF_HUB_DISABLE_XET", "1")
import argparse
import json
import sys
from pathlib import Path


def emit(obj: dict):
    sys.stdout.write(json.dumps(obj, ensure_ascii=False) + "\n")
    sys.stdout.flush()


def get_cached_whisper_models() -> list[str]:
    hub = Path.home() / ".cache" / "huggingface" / "hub"
    if not hub.exists():
        return []
    cached = []
    for repo in [
        "mlx-community/whisper-small-mlx",
        "mlx-community/whisper-medium-mlx",
        "mlx-community/whisper-large-v3-turbo",
    ]:
        folder_name = "models--" + repo.replace("/", "--")
        if (hub / folder_name / "snapshots").exists():
            cached.append(repo)
    return cached


def get_installed_argos_codes() -> list[str]:
    try:
        import argostranslate.translate
        langs = argostranslate.translate.get_installed_languages()
        return sorted({l.code for l in langs})
    except Exception:
        return []


def cmd_status():
    emit({
        "type": "status_info",
        "whisper_models": get_cached_whisper_models(),
        "argos_langs": get_installed_argos_codes(),
    })


def cmd_download_model(repo: str):
    try:
        emit({"type": "progress", "item": repo, "status": "downloading", "message": f"Downloading {repo.split('/')[-1]}..."})
        import mlx_whisper
        import numpy as np
        silence = np.zeros(8000, dtype=np.float32)
        mlx_whisper.transcribe(silence, path_or_hf_repo=repo)
        emit({"type": "progress", "item": repo, "status": "done", "message": f"{repo.split('/')[-1]} ready!"})
    except Exception as e:
        emit({"type": "progress", "item": repo, "status": "error", "message": str(e)})


def cmd_download_lang(code: str):
    try:
        import argostranslate.package
        emit({"type": "progress", "item": code, "status": "downloading", "message": f"Updating package index for {code}..."})
        argostranslate.package.update_package_index()
        available = argostranslate.package.get_available_packages()

        # Install pairs involving `code` and `en` (e.g. code->en and en->code)
        to_install = [
            pkg for pkg in available
            if (pkg.from_code == code and pkg.to_code == "en")
            or (pkg.from_code == "en" and pkg.to_code == code)
            or (code == "zh" and pkg.from_code in ("zh", "zt") and pkg.to_code == "en")
        ]
        if not to_install:
            emit({"type": "progress", "item": code, "status": "done", "message": f"{code.upper()} uses fast cloud + Whisper AI (no offline pack needed)"})
            return

        for idx, pkg in enumerate(to_install, 1):
            emit({"type": "progress", "item": code, "status": "downloading", "message": f"Downloading offline pack {pkg.from_code}->{pkg.to_code} ({idx}/{len(to_install)})..."})
            path = pkg.download()
            argostranslate.package.install_from_path(path)

        emit({"type": "progress", "item": code, "status": "done", "message": f"Offline pack for {code.upper()} installed!"})
    except Exception as e:
        emit({"type": "progress", "item": code, "status": "error", "message": str(e)})


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["status", "download-model", "download-lang"])
    parser.add_argument("--target", default="")
    args = parser.parse_args()

    if args.action == "status":
        cmd_status()
    elif args.action == "download-model":
        cmd_download_model(args.target)
    elif args.action == "download-lang":
        cmd_download_lang(args.target)


if __name__ == "__main__":
    main()
