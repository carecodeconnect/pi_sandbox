;;; $DOOMDIR/packages.el -*- lexical-binding: t; no-byte-compile: t -*-

;; To install a package:
;;
;;   1. Declare them here in a `package!' statement,
;;   2. Run 'doom sync' in the shell,
;;   3. Restart Emacs.
;;
;; Use 'C-h f package\!' to look up documentation for the `package!' macro.


;; To install SOME-PACKAGE from MELPA, ELPA or emacsmirror:
;; (package! some-package)

;; To install a package directly from a remote git repo, you must specify a
;; `:recipe'. You'll find documentation on what `:recipe' accepts here:
;; https://github.com/radian-software/straight.el#the-recipe-format
;; (package! another-package
;;   :recipe (:host github :repo "username/repo"))

;; If the package you are trying to install does not contain a PACKAGENAME.el
;; file, or is located in a subdirectory of the repo, you'll need to specify
;; `:files' in the `:recipe':
;; (package! this-package
;;   :recipe (:host github :repo "username/repo"
;;            :files ("some-file.el" "src/lisp/*.el")))

;; If you'd like to disable a package included with Doom, you can do so here
;; with the `:disable' property:
;; (package! builtin-package :disable t)

;; You can override the recipe of a built in package without having to specify
;; all the properties for `:recipe'. These will inherit the rest of its recipe
;; from Doom or MELPA/ELPA/Emacsmirror:
;; (package! builtin-package :recipe (:nonrecursive t))
;; (package! builtin-package-2 :recipe (:repo "myfork/package"))

;; Specify a `:branch' to install a package from a particular branch or tag.
;; This is required for some packages whose default branch isn't 'master' (which
;; our package manager can't deal with; see radian-software/straight.el#279)
;; (package! builtin-package :recipe (:branch "develop"))

;; Use `:pin' to specify a particular commit to install.
;; (package! builtin-package :pin "1a2b3c4d5e")


;; Doom's packages are pinned to a specific commit and updated from release to
;; release. The `unpin!' macro allows you to unpin single packages...
;; (unpin! pinned-package)
;; ...or multiple packages
;; (unpin! pinned-package another-pinned-package)
;; ...Or *all* packages (NOT RECOMMENDED; will likely break things)
;; (unpin! t)

(package! shell-maker :pin "6745635b4f5e62c3fe07a0f09b8dd4d92b79839d")
(package! acp :pin "041470ecff003630e03f061584d41071c36f0124")
(package! agent-shell :pin "d9f31886e18a41be702fb984fee40c3020e7142b")
;; Python LSP preset for Eglot: ty + Ruff through rass (v1.2.2)
(package! eglot-python-preset :pin "8705fa523e2b92850d399aff0180856f3e63f875")
;; Local speech-to-text (whisper.cpp), see voice-local.el
(package! whisper :recipe (:host github :repo "natrys/whisper.el") :pin "dfec03903fe57a99e9e1df3bb0d67395e7a53b8d")
(package! all-the-icons :pin "4778632b29c8c8d2b7cd9ce69535d0be01d846f9")
(package! emojify :pin "1b726412f19896abf5e4857d4c32220e33400b55")
(package! jest-test-mode :pin "a397507d8bb41e4aa6b97994f1d7512e78d3dee3")
(package! nose :disable t)
(package! code-cells :pin "b99013b81712edbb94fdb57cce083d32ad06fbb8")
(package! csv-mode)
(package! quarto-mode :pin "a7b974f7d22ef939eaed8b9919434bcf20b1438f")
(package! mermaid-mode :pin "804dbcb1452e7496ae0c48e20362da6351227246")
(package! feature-mode :pin "8d43c37ddf986af769870da27c31c1911f35b205")
