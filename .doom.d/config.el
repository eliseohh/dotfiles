;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type t)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org-notes/")

;; org-roam + org-roam-ui  (single source of truth — do NOT also set this in custom.el)
(setq org-roam-directory (file-truename "~/org-notes/"))
(after! org-roam-ui
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t))

;; SPC X captures land in the inbox — a file inside the synced folder
(setq +org-capture-todo-file "inbox.org"
      +org-capture-notes-file "inbox.org")

;; ── Alfred: estados, captura y agenda (2026-12-29) ──────────────────────
;; Convenciones compartidas entre Emacs y `alfred org` (ver
;; ~/_personal/alfred/docs/org-doom-review.md).
(after! org
  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAITING(w@/!)" "|" "DONE(d!)" "CANCELLED(c@/!)")))
  (setq org-log-done 'time
        org-deadline-warning-days 3
        org-agenda-start-on-weekday 1)
  (setq org-capture-templates
        '(("t" "Tarea → inbox" entry (file+headline "~/org-notes/inbox.org" "Inbox")
           "* TODO %?\n%i\n%a" :prepend t)
          ("n" "Nota → inbox" entry (file+headline "~/org-notes/inbox.org" "Notes")
           "* %U %?\n%i\n%a" :prepend t)))
  (setq org-agenda-custom-commands
        '(("h" "Hoy" agenda "" ((org-agenda-span 'day)))
          ("s" "Semana" agenda "" ((org-agenda-span 7)))
          ("n" "Next" todo "NEXT")
          ("w" "Esperando" todo "WAITING")
          ("i" "Inbox" todo "TODO" nil ("~/org-notes/inbox.org")))))

;; ── Native compilation on Windows (added during perf setup) ─────────────
;; This Emacs 30.2 build (MSVCRT, MSYS2 gcc-14.2 runtime) bundles libgccjit's
;; dependencies but not libgccjit itself.  A matching libgccjit-0.dll was
;; placed in w64devkit/bin, and .eln files are linked with w64devkit's
;; gcc/as/ld.  Point the driver at w64devkit's CRT objects + libgcc (plus a
;; libgcc_s.a shim, since w64devkit ships only a static libgcc).  This makes
;; native-comp self-contained even if the LIBRARY_PATH env var is cleared.
(when (eq system-type 'windows-nt)
  (let ((gcclib (car (last (file-expand-wildcards
                            "C:/C/w64devkit/lib/gcc/x86_64-w64-mingw32/*")))))
    (when (and gcclib (file-exists-p "C:/C/w64devkit/lib/dllcrt2.o"))
      (setenv "LIBRARY_PATH"
              (mapconcat #'identity
                         (list "C:/C/w64devkit/lib" gcclib)
                         path-separator)))))


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
;; ── Cross-device sync hygiene: Windows (here) ⇄ Boox Lumi 2 (Linux) ──────
;; Notes in `org-directory' are edited on both machines, so save them with
;; Unix (LF) endings and keep foreign temp files out of agenda + org-roam.
;;
;; Emacs' own clutter is already handled by Doom: `make-backup-files' and
;; `create-lockfiles' are nil (no `foo.org~' / `.#foo.org'), and auto-saves
;; (`#foo.org#') are redirected into the cache dir — none touch ~/org-notes/.
;; What we defend against here are the temp files the Boox note app and its
;; sync client leave behind while you write on the tablet.

;; 1. Save org files with Unix (LF) line endings (no CRLF, no BOM).
(add-hook 'org-mode-hook
          (defun +org-unix-line-endings-h ()
            "Write org buffers with LF EOL so they render cleanly on Linux/Boox."
            (setq buffer-file-coding-system 'utf-8-unix)))

;; 2. Only treat *real* notes as agenda files. A note is `foo.org'; skip any
;;    basename starting with `.', `#' or `~' — i.e. `.#foo.org' (lock),
;;    `#foo.org#' (auto-save) and `~foo.org' (Boox/temp scratch).
;;    Additionally exclude non-actionable lists from the agenda (they stay in
;;    org-roam): games, books, the Orgzly manual and Academic notes.
(defvar +org-agenda-exclude
  '("personal/juegos.org"
    "personal/libros.org"
    "Primeros pasos con Orgzly.org"
    "^Academic/")
  "Vault-relative paths excluded from `org-agenda-files'.")

(defun +org-agenda-file-p (f)
  (let ((rel (file-relative-name f org-directory)))
    (not (seq-some (lambda (re) (string-match-p re rel)) +org-agenda-exclude))))

(defun +org-refresh-agenda-files-h (&rest _)
  "Rescan `org-directory' for agenda files.
`directory-files-recursively' only snapshots the tree once, so files
or folders created after startup (e.g. a freshly synced `personal/agenda.org')
stay invisible until a reload. Re-run it before every agenda build so new
notes show up automatically."
  (setq org-agenda-files
        (seq-filter #'+org-agenda-file-p
                    (directory-files-recursively org-directory "\\`[^.#~].*\\.org\\'"))))

;; Build the list once now, and refresh it before each agenda/todo view.
(+org-refresh-agenda-files-h)
(advice-add 'org-agenda    :before #'+org-refresh-agenda-files-h)
(advice-add 'org-todo-list :before #'+org-refresh-agenda-files-h)

;; 3. Apply the same exclusions to org-roam's file indexer (matched against
;;    the path relative to `org-roam-directory'), keeping org-roam's defaults.
(after! org-roam
  (setq org-roam-file-exclude-regexp
        (append (ensure-list org-roam-file-exclude-regexp)
                '("\\(?:\\`\\|/\\)[.#~][^/]*\\'"  ; name starts with . # or ~
                  "~\\'"))))                       ; …or ends with ~ (backups)

;; ── Toolchain PATH for LSP servers and formatters ────────────────────────
;; Emacs' PATH at runtime does not reliably match the environment it was
;; started with: the systemd unit (see ~/.config/environment.d/10-dev-path.conf)
;; sets the right PATH — `initial-environment' proves it arrives — but by the
;; time eglot looks for a server, `exec-path' has been replaced by a
;; shell-derived value that omits the Go and ghcup directories. Rather than
;; depend on that, pin the directories we need explicitly. Without this, eglot
;; silently fails to start gopls/HLS and apheleia can't find gofmt.
;;
;; Keep in sync with ~/.config/environment.d/10-dev-path.conf and config.fish.
(defun +my/nvm-bin-dirs ()
  "Return bin/ dirs of every Node version under nvm.fish's data dir, newest first.
Globbed rather than hardcoded: pinning one version means `nvm install' silently
strips tsserver, elm-language-server and prettier from Emacs' PATH."
  (nreverse
   (sort (file-expand-wildcards "~/.local/share/nvm/v*/bin") #'string<)))

(defvar +my/extra-bin-dirs
  (append '("/usr/local/go/bin"                    ; go, gofmt
            "~/go/bin"                             ; gopls, gotests, gomodifytags, gore
            "~/.ghcup/bin"                         ; ghc, cabal, haskell-language-server
            "~/.cabal/bin")
          (+my/nvm-bin-dirs)                       ; tsserver, elm-language-server, prettier
          '("~/.local/bin"))
  "Directories holding language servers and formatters.
Prepended to `exec-path' and $PATH so subprocesses inherit them too.")

(let ((dirs (seq-filter #'file-directory-p
                        (mapcar #'expand-file-name +my/extra-bin-dirs))))
  (dolist (dir (reverse dirs))
    (cl-pushnew dir exec-path :test #'string=))
  (setenv "PATH" (string-join (append dirs (list (getenv "PATH"))) path-separator)))

;; apheleia defaults Haskell to fourmolu; we installed ormolu (cabal install
;; ormolu). Without this, `(format +onsave)' calls a binary that isn't there
;; and saving a .hs file silently does nothing.
(after! apheleia
  (dolist (mode '(haskell-mode haskell-ts-mode literate-haskell-mode))
    (setf (alist-get mode apheleia-mode-alist) 'ormolu)))

;; ── agent-shell: drive opencode from inside Emacs ────────────────────────
;; opencode speaks ACP (`opencode acp'), and agent-shell is the Emacs ACP
;; client. This is unrelated to Doom's :tools llm module (gptel), which talks
;; to LLM APIs directly and cannot drive an agent CLI.
;;
;; The defaults already fit this machine: `agent-shell-opencode-acp-command' is
;; ("opencode" "acp"), and opencode lives in the nvm bin dir that config.el
;; already puts on `exec-path'. `agent-shell-opencode-default-model-id' is left
;; nil on purpose so the model comes from ~/.config/opencode/opencode.json
;; (currently opencode-go/kimi-k2.7-code) — one source of truth for CLI and
;; Emacs alike.
(require 'acp nil t)
(require 'agent-shell nil t)

(map! :leader
      :desc "OpenCode agent shell" "o c" #'agent-shell-opencode-start-agent)

;; ── Inline images + paste images in Org (Obsidian-style) ────────────────
;; Emacs 31 / Org 9.8 already ship a native `yank-media' handler for images:
;; copying an image puts it in `org-attach-id-dir' (Doom sets that to
;; `~/org-notes/.attach/') and inserts a link. Two things were missing:
;;   1. `org-startup-with-inline-images' is nil, so links stay as text
;;      until you toggle them (Doom's `zi'). Show images on open instead.
;;   2. `yank-media' has no keybinding in Org. Bind a free key so pasting
;;      an image is one keystroke (C-y is still plain `org-yank').
(after! org
  (setq org-startup-with-inline-images t))

(map! :after org :map org-mode-map
      :desc "Paste image from clipboard" "C-c C-x i" #'yank-media)
