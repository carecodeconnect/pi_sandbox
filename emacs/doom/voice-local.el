;;; voice-local.el --- Dictate into any buffer with whisper.el -*- lexical-binding: t; -*-
;;
;; Loaded from config.el. Local speech-to-text through whisper.cpp on the CPU;
;; no audio leaves the machine. Build it first: install/whisper-el.sh
;;   SPC o v   start recording; SPC o v again stops and inserts the text at point
;; In an agent-shell buffer the text lands in the prompt for review; RET sends it.

(use-package! whisper
  :commands (whisper-run whisper-file)
  :init
  (map! :leader :desc "Dictate (whisper)" "o v" #'whisper-run)
  :config
  (setq whisper-install-directory (expand-file-name "~/.local/share/whisper-el/")
        ;; install/whisper-el.sh builds whisper.cpp; don't compile from inside Emacs
        whisper-install-whispercpp 'manual
        whisper-model (or (getenv "WHISPER_MODEL") "base.en")
        whisper-language "en"
        ;; leave half the cores for a local LLM running its MoE experts on the CPU
        whisper-use-threads (max 1 (/ (num-processors) 2))
        whisper-display-transcription-buffer nil))
