;;; ui-local.el --- project sidebar and emoji -*- lexical-binding: t; -*-

;; Loaded from config.el.
;;   SPC o e   project sidebar (treemacs); Doom's own key for it, SPC o p, is pi here
;;   SPC o E   show the current file in the sidebar

(map! :leader
      (:when (modulep! :ui treemacs)
       :desc "Project sidebar"      "o e" #'+treemacs/toggle
       :desc "Find file in sidebar" "o E" #'treemacs-find-file))

;; Emoji as images, in text and in comments and strings of code. The image set is
;; downloaded once by install/emacs-doom.sh (the same as M-x emojify-download-emoji).
;; Plain-text faces such as :) are left alone: only real emoji and :name: codes change.
(use-package! emojify
  :hook (doom-first-buffer . global-emojify-mode)
  :init
  (setq emojify-emojis-dir (concat doom-cache-dir "emojis/")
        emojify-emoji-styles '(unicode github)
        emojify-program-contexts '(comments string)
        emojify-download-emojis-p nil))
