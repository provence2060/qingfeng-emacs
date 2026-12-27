;;; qf-platform.el --- Machine-specific entry points  -*- lexical-binding: t; -*-

(defvar qf-vault nil "Local notes directory, configured in init-local.el.")
(defvar qf-lab (expand-file-name "~/MathLab/lab"))

;; GUI launches do not necessarily inherit the interactive shell's PATH.
(dolist (dir (if (eq system-type 'darwin)
                 '("/usr/local/bin" "/opt/homebrew/bin" "/Library/TeX/texbin")
               (list (expand-file-name "~/.local/bin")
                     (format "/usr/local/texlive/2026/bin/%s-linux"
                             (car (split-string system-configuration "-"))))))
  (when (and (file-directory-p dir) (not (member dir exec-path)))
    (push dir exec-path)
    (setenv "PATH" (concat dir path-separator (getenv "PATH")))))

(defvar qf-cjk-font "Noto Sans Mono CJK SC"
  "Simplified Chinese font family, or nil to keep the system defaults.")

(defun qf-setup-cjk-font ()
  "Fit full-width Chinese characters to two Latin columns in graphical Emacs."
  (when (and qf-cjk-font (display-graphic-p))
    (let* ((spec (font-spec :family qf-cjk-font))
           (match (find-font spec))
           (latin (font-at 0 nil "M"))
           (size (and latin (font-get latin :size))))
      (when (and match (string-equal (font-get match :family) qf-cjk-font)
                 (numberp size) (> size 0))
        ;; A relative scale keeps text-scale-adjust working in lecture buffers.
        (unless (assoc qf-cjk-font face-font-rescale-alist)
          (push (cons qf-cjk-font (/ (* 2.0 (frame-char-width)) size))
                face-font-rescale-alist))
        (dolist (range '(han cjk-misc (#xff01 . #xff60)))
          (set-fontset-font t range spec))))))

(add-hook 'after-init-hook #'qf-setup-cjk-font)

(defun qf-open-external (file)
  "Open local FILE without passing its name through a shell."
  (when (or (file-remote-p file) (not (file-regular-p file)))
    (user-error "没有找到本机文件：%s" file))
  (let ((program (if (eq system-type 'darwin) "open" "xdg-open")))
    (unless (executable-find program) (user-error "缺少 %s" program))
    (start-process "qingfeng-open" nil program (expand-file-name file))))

(provide 'qf-platform)
