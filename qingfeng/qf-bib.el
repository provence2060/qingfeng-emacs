;;; qf-bib.el --- Search one local BibTeX file on demand  -*- lexical-binding: t; -*-

(require 'bibtex)
(require 'qf-reading)

(defvar-local qf-bib-file nil "Last bibliography selected for this buffer.")
(put 'qf-bib-file 'risky-local-variable t)

(defun qf-bib-entries (file)
  "Return completion labels and keys from the saved local bibliography FILE."
  (unless (and (not (file-remote-p file)) (string-equal (file-name-extension file) "bib")
               (file-regular-p file) (file-readable-p file))
    (user-error "请选择本机可读的 .bib 文件"))
  (let ((buffer (get-file-buffer file)) (seen (make-hash-table :test #'equal)) entries)
    (when (and buffer (buffer-modified-p buffer)) (user-error "请先保存书目文件"))
    (with-temp-buffer
      (insert-file-contents file)
      ;; Emacs 30.2 can revisit the last entry forever on an unterminated line.
      (goto-char (point-max))
      (unless (bolp) (insert "\n"))
      (bibtex-set-dialect nil t)
      (let ((bibtex-sort-ignore-string-entries t))
        (bibtex-map-entries
         (lambda (key _beg _end)
           (let* ((fields (bibtex-parse-entry t))
                  (text (string-join
                         (delq nil (list key (cdr (assoc-string "year" fields t))
                                         (cdr (assoc-string "author" fields t))
                                         (cdr (assoc-string "title" fields t)))) "  ·  ")))
             (when (gethash (downcase key) seen) (user-error "书目中有重复引用键：%s" key))
             (puthash (downcase key) t seen)
             (push (cons (replace-regexp-in-string "[ \t\n\r]+" " " text) key) entries))))))
    (or (nreverse entries) (user-error "未找到可识别的 BibTeX 条目"))))

(defun qf-bib-visit (file key)
  "Visit KEY in FILE without searching other bibliographies."
  (unless (file-regular-p file) (user-error "书目已移动，请重新选择"))
  (let* ((enable-local-variables nil) (enable-local-eval nil)
         (buffer (find-file-noselect file)))
    (with-current-buffer buffer
      (unless (and (not (buffer-modified-p)) (verify-visited-file-modtime buffer)
                   (bibtex-search-entry key))
        (user-error "书目有变化，请重新核对条目")))
    (pop-to-buffer buffer)))

(defun qf-bib (file)
  "Choose a citation from FILE.  With a prefix, choose a different bibliography."
  (interactive
   (list (or (and (not current-prefix-arg) qf-bib-file)
             (let ((default-directory (if (file-remote-p default-directory)
                                          (expand-file-name "~/") default-directory)))
               (read-file-name "本机 BibTeX 书目：" nil nil t nil
                               (lambda (f) (and (not (file-remote-p f))
                                                (or (file-directory-p f) (string-suffix-p ".bib" f)))))))))
  (let* ((path (expand-file-name file)) (entries (qf-bib-entries path))
         (choice (completing-read "作者、年份、题名或引用键：" entries nil t))
         (key (qf-check-key (cdr (assoc choice entries))))
         (action (completing-read "文献操作：" '("cite 插入引用" "bib 定位条目" "pdf 打开论文" "md 阅读笔记")
                                  nil t nil nil "cite 插入引用")))
    (setq qf-bib-file path)
    (pcase action
      ("cite 插入引用" (insert "\\cite{" key "}"))
      ("bib 定位条目" (qf-bib-visit path key))
      ("pdf 打开论文" (qf-paper key))
      ("md 阅读笔记" (qf-reading-note key)))))

(provide 'qf-bib)
