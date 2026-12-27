;;; qf-math.el --- Mathematical writing and the 2022 teaching templates  -*- lexical-binding: t; -*-

(require 'reftex)
(defvar qf-root)
(defconst qf-templates '(("lt" . "liti") ("lx" . "lianxi") ("zt" . "zhenti")))
(defvar-local qf-answer nil)
(defvar qf-tex-mode)

(defun qf-template (key)
  "Expand an original S-EMACS exercise template as plain text, never Lisp."
  (interactive (list (completing-read "lt 例题 / lx 练习 / zt 真题：" qf-templates nil t)))
  (let* ((name (or (cdr (assoc key qf-templates)) (user-error "未知模板")))
         (dir (expand-file-name "../snippets/latex-mode/" qf-root))
         (body (with-temp-buffer
                 (insert-file-contents (expand-file-name name dir))
                 (goto-char (point-min))
                 (re-search-forward "^# --\n")
                 (buffer-substring-no-properties (point) (point-max))))
         (fields (split-string body "\\$[10][ \t]*")))
    (unless (= 3 (length fields)) (user-error "旧模板的占位符已改变"))
    (insert (car fields))
    (let ((start (point)))
      (insert (nth 1 fields))
      (setq qf-answer (point-marker))
      (insert (nth 2 fields))
      (goto-char start))
    (message "先写题面，C-c q n 跳到解答。环境定义由原讲义提供。")))

(defun qf-next-answer ()
  (interactive)
  (unless (and qf-answer (marker-buffer qf-answer)) (user-error "请先插入教学模板"))
  (goto-char qf-answer)
  (setq qf-answer nil))

(defun qf-tab ()
  "Only expand a short key when it is the whole indented line."
  (interactive)
  (let ((key (string-trim (buffer-substring-no-properties (line-beginning-position) (point)))))
    (if (and (eolp) (assoc key qf-templates))
        (atomic-change-group
          (delete-region (- (point) (length key)) (point))
          (qf-template key))
      (let ((qf-tex-mode nil))
        (call-interactively (or (key-binding (kbd "TAB")) #'indent-for-tab-command))))))

(define-minor-mode qf-tex-mode
  "Expand the three teaching keys on TAB in LaTeX buffers."
  :lighter " 清风"
  :keymap (let ((map (make-sparse-keymap)))
            (keymap-set map "TAB" #'qf-tab)
            (keymap-set map "C-c q n" #'qf-next-answer)
            map))

(defun qf-matrix (input)
  "Insert a bmatrix from rows separated by semicolons or newlines."
  (interactive (list (if (use-region-p) (buffer-substring-no-properties (region-beginning) (region-end))
                       (read-string "矩阵：空格分列，分号分行：" nil nil "1 0; 0 1"))))
  (let* ((rows (mapcar (lambda (r) (split-string r "[ \t&]+" t))
                       (split-string (string-trim input) "[;；\n]")))
         (n (length (car rows))))
    (unless (and (> n 0) (seq-every-p (lambda (r) (= n (length r))) rows))
      (user-error "矩阵不能为空，各行列数必须相同"))
    (atomic-change-group
      (when (use-region-p) (delete-region (region-beginning) (region-end)))
      (insert "\\begin{bmatrix}\n  "
              (mapconcat (lambda (row) (string-join row " & ")) rows " \\\\\n  ")
              "\n\\end{bmatrix}"))))

(defun qf-tex-setup ()
  ;; Higham's type-specific labels; keep ordinary environments and eqref.
  (setq-local reftex-label-alist
              (append '(("theorem" ?h "thm." "~\\ref{%s}" t ("Theorem" "定理"))
                        ("lemma" ?l "lem." "~\\ref{%s}" t ("Lemma" "引理"))
                        ("algorithm" ?a "alg." "~\\ref{%s}" t ("Algorithm" "算法"))
                        ("definition" ?d "def." "~\\ref{%s}" t ("Definition" "定义"))
                        (nil ?e "eq." "~\\eqref{%s}" nil nil))
                      (default-value 'reftex-label-alist)))
  (reftex-mode 1)
  (qf-tex-mode 1))

(provide 'qf-math)
