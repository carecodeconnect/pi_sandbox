#!/usr/bin/env bash
# Local speech-to-text for Emacs (whisper.el): builds whisper.cpp for the CPU and downloads
# a model into the directory voice-local.el points whisper.el at. Idempotent.
# CPU on purpose: the 8 GB GPU is full whenever a local LLM is loaded.
#   WHISPER_MODEL=small.en ./install/whisper-el.sh     a larger, more accurate model
set -euo pipefail
WHISPER_CPP_TAG="${WHISPER_CPP_TAG:-v1.9.6}"
MODEL="${WHISPER_MODEL:-base.en}"
dir="${WHISPER_EL_DIR:-$HOME/.local/share/whisper-el}"; src="$dir/whisper.cpp"
for c in git cmake ffmpeg; do command -v "$c" >/dev/null || { echo "$c not found: sudo apt install $c" >&2; exit 1; }; done
mkdir -p "$dir"
[ -d "$src/.git" ] || git clone -q --depth 1 --branch "$WHISPER_CPP_TAG" https://github.com/ggml-org/whisper.cpp "$src"
if [ ! -x "$src/build/bin/whisper-cli" ]; then
  cmake -S "$src" -B "$src/build" -DCMAKE_BUILD_TYPE=Release -DGGML_CUDA=OFF -DGGML_VULKAN=OFF >/dev/null
  nice cmake --build "$src/build" --config Release -j "${WHISPER_BUILD_JOBS:-4}" --target whisper-cli >/dev/null
fi
[ -f "$src/models/ggml-$MODEL.bin" ] || bash "$src/models/download-ggml-model.sh" "$MODEL" "$src/models" >/dev/null 2>&1
"$src/build/bin/whisper-cli" -m "$src/models/ggml-$MODEL.bin" -f "$src/samples/jfk.wav" -nt -np 2>/dev/null | tr -s "\n " " " | sed "s/^/test transcript:/"; echo
echo "done: $src (model $MODEL). In Doom: SPC o v to dictate."
