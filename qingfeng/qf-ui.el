;;; qf-ui.el --- Built-in display and navigation tools  -*- lexical-binding: t; -*-

(require 'recentf)
(defvar qf-cache)
(defvar qf-vault)
(defvar qf-theme 'modus-operandi-tinted
  "Initial theme.  Set to modus-vivendi-tinted for dark or nil for no change.")
(defvar qf-recent-enabled t "Keep a private list of recently visited local files.")
(defvar qf-vertical-completion t "Use built-in vertical completion.")

(defun qf-toggle-theme ()
  "Switch the two Qingfeng palettes without disabling unrelated themes."
  (interactive)
  (let* ((light 'modus-operandi-tinted) (dark 'modus-vivendi-tinted)
         (current (car custom-enabled-themes)))
    (when (and current (not (memq current (list light dark))))
      (user-error "当前使用自选主题；请先用 M-x disable-theme 停用它"))
    (when current (disable-theme current))
    (load-theme (if (eq current light) dark light) t)))

(defun qf-private-file-p (file)
  "Exclude remote, temporary, personal and generated paths without opening FILE."
  (or (file-remote-p file)
      (let ((path (expand-file-name file)))
        (or (string-match-p "/\\.\\(?:cache\\|ssh\\|gnupg\\|git\\)\\(?:/\\|\\'\\)" path)
            (string-match-p "/\\(?:\\.env\\(?:\\..*\\)?\\|\\.authinfo\\|\\.netrc\\|init-local\\.el\\|custom\\.el\\|.*\\.gpg\\)\\'" path)
            (backup-file-name-p path)
            (seq-some (lambda (dir)
                        (and dir (string-prefix-p (file-name-as-directory (expand-file-name dir)) path)))
                      (list qf-cache user-emacs-directory temporary-file-directory qf-vault))))))

(defun qf-recent-files ()
  "Choose a local file on demand; never print history on the workbench."
  (interactive)
  (unless (and qf-recent-enabled recentf-mode) (user-error "最近文件记录未开启"))
  (let ((files (seq-remove #'qf-private-file-p recentf-list)))
    (unless files (user-error "暂无最近文件；练习稿请按 C-c q h"))
    (let ((file (completing-read "最近文件：" files nil t nil nil (car files))))
      (unless (and (member file files) (file-regular-p file) (file-readable-p file))
        (user-error "文件已移动或不可读"))
      (find-file file))))

(defun qf-search-lines ()
  "Show matching lines in the current document, not the workbench itself."
  (interactive)
  (when (derived-mode-p 'qf-home-mode)
    (switch-to-buffer (read-buffer "选择要搜索的稿件：" (other-buffer) t)))
  (call-interactively #'occur))

(defun qf-editor-display ()
  (hl-line-mode 1)
  (setq-local mode-line-position '(" %l 行  %c 列  %p ")))

(defun qf-setup-recent-files ()
  "Keep the workbench history separate from user-managed recentf settings."
  (when (and qf-recent-enabled (not recentf-mode))
    (setopt recentf-save-file (expand-file-name "recentf" qf-cache)
            recentf-save-file-modes #o600
            recentf-auto-cleanup 'never
            recentf-initialize-file-name-history nil
            recentf-max-saved-items 50)
    (add-to-list 'recentf-exclude #'qf-private-file-p)
    (add-to-list 'recentf-keep #'file-remote-p)
    (recentf-mode 1)
    (setq recentf-list (seq-remove #'qf-private-file-p recentf-list))))

(defun qf-ui-setup ()
  "Apply local preferences after init-local.el, batching theme allocations."
  (let ((gc-cons-threshold (max gc-cons-threshold (* 32 1024 1024))))
    (when (and qf-theme (not custom-enabled-themes)) (load-theme qf-theme t))
    (when qf-vertical-completion (fido-vertical-mode 1))
    (qf-setup-recent-files)))

(add-hook 'text-mode-hook #'qf-editor-display)
(add-hook 'prog-mode-hook #'qf-editor-display)
(unless noninteractive (add-hook 'after-init-hook #'qf-ui-setup))

(provide 'qf-ui)
