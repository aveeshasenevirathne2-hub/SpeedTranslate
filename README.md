# SpeedTranslate

A macOS app that listens to system audio, transcribes speech with Whisper, and translates it live.

## Requirements
- macOS (Apple Silicon recommended for mlx-whisper)
- Python 3.10+
- Xcode command line tools
- Screen & System Audio Recording permission

## Setup
    pip3 install -r requirements.txt
    python3 language_manager.py download-model --target mlx-community/whisper-small-mlx
    python3 language_manager.py download-lang --target zh

## Build
    swiftc -O -parse-as-library SpeedTranslateApp.swift -o SpeedTranslate
    swiftc -O -parse-as-library AudioCapture.swift -o audio-capture

## Notes
- Sinhala (si) uses Whisper transcription; Argos does not provide an offline Sinhala pack.
