;;; qf-reading.el --- Visit local reading material by citation key  -*- lexical-binding: t; -*-

(require 'qf-platform)

(defvar qf-paper-directory nil "Local directory of KEY.pdf files.")
(defvar qf-reading-directory nil "Local directory of KEY.md files.")

(defun qf-key-at-point ()
  "Read one key in a LaTeX citation, BibTeX heading or Markdown @citation."
  (save-excursion
    (let ((chars "[:alnum:]_.:+-"))
      (when (eq (char-after) ?@) (forward-char))
      (skip-chars-backward chars)
      (let ((start (point)))
        (skip-chars-forward chars)
        (unless (= start (point))
          (buffer-substring-no-properties start (point)))))))

(defun qf-read-key ()
  (let ((key (if (use-region-p)
                 (string-trim (buffer-substring-no-properties (region-beginning) (region-end)))
               (qf-key-at-point))))
    (or key (read-string "引用键："))))

(defun qf-check-key (key)
  "Accept one citation key suitable for a local filename and a LaTeX citation."
  (unless (and (stringp key) (string-match-p "\\`[[:alnum:]_][[:alnum:]_.:+-]*\\'" key))
    (user-error "请选择一个引用键，例如 Higham2002"))
  key)

(defun qf-reading-file (key directory suffix)
  "Resolve a single existing local file, rejecting symlinks outside DIRECTORY."
  (qf-check-key key)
  (let ((dir (or directory (read-directory-name (format "选择 %s 所在目录：" suffix) nil nil t))))
    (unless (and (file-name-absolute-p dir) (not (file-remote-p dir)) (file-directory-p dir))
      (user-error "请选择本机目录"))
    (let ((file (expand-file-name (concat key suffix) dir)))
      (unless (and (file-in-directory-p file dir) (file-regular-p file) (file-readable-p file))
        (user-error "未找到目录内可读的 %s%s" key suffix))
      file)))

(defun qf-paper (key)
  "Open the local PDF for KEY in the system reader."
  (interactive (list (qf-read-key)))
  (qf-open-external (qf-reading-file key qf-paper-directory ".pdf")))

(defun qf-reading-note (key)
  "Visit the existing Markdown note for KEY, without creating a new note."
  (interactive (list (qf-read-key)))
  (find-file (qf-reading-file key qf-reading-directory ".md")))

(provide 'qf-reading)
