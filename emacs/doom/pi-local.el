;;; pi-local.el --- agent-shell + pi + local models -*- lexical-binding: t; -*-

;; Loaded from config.el. Claude Code stays on SPC o c; pi is added beside it:
;;   SPC o p   pi, default model (ollama)
;;   SPC o P   pi, llama.cpp (start scripts/qwen36-vulkan-serve first)
;;   SPC o M   pi, choose one of `my/pi-models'
;;   SPC o L   Claude Code on a local ollama model (to compare with pi)
;;   SPC o o   OpenCode, default model (ollama)
;;   SPC o O   OpenCode, choose one of `my/opencode-models'
;;   SPC o e   project sidebar (treemacs); Doom's own key for it, SPC o p, is pi here
;;   SPC o E   show the current file in the sidebar
;; Models are "provider/id" as defined in pi_sandbox/config/models.json.

(defvar my/pi-ollama-model "local-ollama/qwen3.6-35b-64k"
  "Default pi model.")
(defvar my/pi-llamacpp-model "local-llamacpp/qwen3.6-35b-a3b"
  "Model served by llama-server on port 8080.")
(defvar my/pi-models
  (list my/pi-ollama-model
        "local-ollama/qwen4-35b-64k"
        my/pi-llamacpp-model
        "local-ollama/nemotron-3.5-lightning-64k")
  "Models offered by `my/pi-select'.")

(defun my/pi-start (model)
  "Start a new pi agent-shell using MODEL."
  (require 'agent-shell)
  (unless (executable-find "pi-acp")
    (user-error "pi-acp not found; run pi_sandbox/install/emacs-doom.sh"))
  (let ((config (copy-alist (agent-shell-pi-make-agent-config))))
    (setf (alist-get :default-model-id config) (lambda () model))
    (agent-shell-start :config config)))

(defun my/pi ()
  "Start pi on the default ollama model."
  (interactive)
  (my/pi-start my/pi-ollama-model))

(defun my/pi-llamacpp ()
  "Start pi on the llama.cpp server."
  (interactive)
  (my/pi-start my/pi-llamacpp-model))

(defun my/pi-select (model)
  "Start pi on MODEL, chosen from `my/pi-models'."
  (interactive (list (completing-read "pi model: " my/pi-models nil t)))
  (my/pi-start model))

;; Same shell UI and model as `my/pi', different harness. Your normal Claude Code
;; login (SPC o c) is untouched: these variables apply to this client only.
(defvar agent-shell-anthropic-authentication)
(defvar agent-shell-anthropic-claude-environment)
(defun my/claude-local (model)
  "Start Claude Code against ollama MODEL (a bare ollama name)."
  (interactive
   (list (completing-read
          "ollama model: "
          (delq nil (mapcar (lambda (m)
                              (and (string-prefix-p "local-ollama/" m)
                                   (string-remove-prefix "local-ollama/" m)))
                            my/pi-models))
          nil t)))
  (require 'agent-shell)
  (let ((config (copy-alist (agent-shell-anthropic-make-claude-code-config))))
    (setf (alist-get :buffer-name config) "Claude-local"
          (alist-get :mode-line-name config) "Claude-local"
          (alist-get :default-model-id config) (lambda () nil)
          (alist-get :client-maker config)
          (lambda (buffer)
            (let ((agent-shell-anthropic-authentication
                   (agent-shell-anthropic-make-authentication :login t))
                  (agent-shell-anthropic-claude-environment
                   (append
                    (list "ANTHROPIC_BASE_URL=http://127.0.0.1:11434"
                          "ANTHROPIC_AUTH_TOKEN=ollama"
                          (concat "ANTHROPIC_MODEL=" model)
                          (concat "ANTHROPIC_DEFAULT_OPUS_MODEL=" model)
                          (concat "ANTHROPIC_DEFAULT_SONNET_MODEL=" model)
                          (concat "ANTHROPIC_DEFAULT_HAIKU_MODEL=" model)
                          "CLAUDE_CODE_MAX_CONTEXT_TOKENS=65536"
                          "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1")
                    (agent-shell-make-environment-variables :inherit-env t))))
              (agent-shell-anthropic-make-claude-client :buffer buffer))))
    (agent-shell-start :config config)))

;; OpenCode through its own ACP server (`opencode acp'), as agent-shell documents.
;; Models are "provider/id" as defined in ~/.config/opencode/opencode.json, which
;; install/opencode.sh points at the local ollama models.
(defvar my/opencode-model "ollama/qwen3.6-35b-64k"
  "Default OpenCode model.")
(defvar my/opencode-models
  (list my/opencode-model
        "ollama/qwen4-35b-64k"
        "ollama/nemotron-3.5-lightning-64k")
  "Models offered by `my/opencode-select'.")

(defun my/opencode-start (model)
  "Start a new OpenCode agent-shell using MODEL."
  (require 'agent-shell)
  (unless (executable-find "opencode")
    (user-error "opencode not found; run pi_sandbox/install/opencode.sh"))
  (let ((config (copy-alist (agent-shell-opencode-make-agent-config))))
    (setf (alist-get :default-model-id config) (lambda () model))
    (agent-shell-start :config config)))

(defun my/opencode ()
  "Start OpenCode on the default ollama model."
  (interactive)
  (my/opencode-start my/opencode-model))

(defun my/opencode-select (model)
  "Start OpenCode on MODEL, chosen from `my/opencode-models'."
  (interactive (list (completing-read "OpenCode model: " my/opencode-models nil t)))
  (my/opencode-start model))

(with-eval-after-load 'agent-shell
  (setq agent-shell-pi-environment
        (agent-shell-make-environment-variables :inherit-env t))
  (setq agent-shell-opencode-environment
        (agent-shell-make-environment-variables :inherit-env t)))

(map! :leader
      :desc "pi (ollama)"       "o p" #'my/pi
      :desc "pi (llama.cpp)"    "o P" #'my/pi-llamacpp
      :desc "pi (choose model)" "o M" #'my/pi-select
      :desc "Claude Code (local model)" "o L" #'my/claude-local
      :desc "OpenCode (ollama)"         "o o" #'my/opencode
      :desc "OpenCode (choose model)"   "o O" #'my/opencode-select
      (:when (modulep! :ui treemacs)
       :desc "Project sidebar"           "o e" #'+treemacs/toggle
       :desc "Find file in sidebar"      "o E" #'treemacs-find-file))
