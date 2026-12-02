;;; emacs-arm.el --- drive agent-shell for bench/harness-compare.py -*- lexical-binding: t; -*-
;; Runs in its own `emacs -Q --batch'; never touches your Emacs session.
;; Env: ARM (pi|claude), MODEL (ollama name), TASK (prompt), TIMEOUT (seconds).
;; No tool permission is ever auto-approved: an unanswered prompt ends in a timeout.
(let ((b (car (file-expand-wildcards "~/.config/emacs/.local/straight/build-*/"))))
  (dolist (d (directory-files b t "^[^.]")) (add-to-list 'load-path d)))
(require 'agent-shell)
(defmacro map! (&rest _) nil)
(load (expand-file-name "../emacs/doom/pi-local.el" (file-name-directory load-file-name)))
(setq agent-shell-session-strategy 'new)
(let* ((model (getenv "MODEL")) (done nil) (sent nil) (tools 0)
       (end (+ (float-time) (string-to-number (or (getenv "TIMEOUT") "900"))))
       (_ (if (equal (getenv "ARM") "pi")
              (my/pi-start (concat "local-ollama/" model))
            (my/claude-local model)))
       (buf (seq-find (lambda (b) (with-current-buffer b (derived-mode-p 'agent-shell-mode)))
                      (buffer-list))))
  (agent-shell-subscribe-to
   :shell-buffer buf
   :on-event (lambda (e)
               (pcase (alist-get :event e)
                 ('tool-call-update (setq tools (1+ tools)))
                 ('turn-complete (when sent (setq done t))))))
  (while (and (not done) (< (float-time) end))
    (accept-process-output nil 0.2)
    (when (and (not sent) (with-current-buffer buf (agent-shell-initialized-p)))
      (setq sent t)
      (princ (format "BENCH_START %f\n" (float-time)))
      (agent-shell-insert :text (getenv "TASK") :submit t :no-focus t :shell-buffer buf)))
  (princ (format "BENCH_END %f done=%s tool_updates=%d\n" (float-time) done tools))
  (with-current-buffer buf (princ (buffer-substring-no-properties (point-min) (point-max))))
  (kill-emacs (if done 0 1)))
