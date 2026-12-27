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

(defun qf-matrix (input &optional determinant)
  "Insert a bmatrix, or a square vmatrix for DETERMINANT, from INPUT rows."
  (interactive (list (if (use-region-p) (buffer-substring-no-properties (region-beginning) (region-end))
                       (read-string "矩阵：空格分列，分号分行：" nil nil "1 0; 0 1"))))
  (let* ((rows (mapcar (lambda (r) (split-string r "[ \t&]+" t))
                       (split-string (string-trim input) "[;；\n]")))
         (n (length (car rows)))
         (env (if determinant "vmatrix" "bmatrix")))
    (unless (and (> n 0) (seq-every-p (lambda (r) (= n (length r))) rows))
      (user-error "矩阵不能为空，各行列数必须相同"))
    (when (and determinant (/= n (length rows))) (user-error "行列式必须是方阵"))
    (atomic-change-group
      (when (use-region-p) (delete-region (region-beginning) (region-end)))
      (insert "\\begin{" env "}\n  "
              (mapconcat (lambda (row) (string-join row " & ")) rows " \\\\\n  ")
              "\n\\end{" env "}"))))

(defconst qf-formulas
  '(("frac 分式" "\\frac{%s}{%s}" "分子" "分母")
    ("sqrt 根式" "\\sqrt{%s}" "被开方项")
    ("int 定积分" "\\int_{%2$s}^{%3$s} %1$s\\,\\mathrm{d}%4$s" "被积函数" "下限" "上限" "变量")
    ("sum 求和" "\\sum_{%2$s}^{%3$s} %1$s" "求和项" "下限（如 k=1）" "上限")
    ("lim 极限" "\\lim_{%2$s\\to %3$s} %1$s" "表达式" "变量" "趋向值")
    ("det 行列式" nil "方阵：空格分列，分号分行")))

(defun qf-formula (choice)
  "Insert a formula in math mode, using the selection as its first argument."
  (interactive (list (completing-read "公式：" qf-formulas nil t)))
  (let* ((spec (or (assoc choice qf-formulas) (user-error "请选择公式类型")))
         (prompts (cddr spec))
         (selection (and (use-region-p)
                         (buffer-substring-no-properties (region-beginning) (region-end))))
         (args (mapcar (lambda (prompt)
                         (let ((text (string-trim (or (and (eq prompt (car prompts)) selection)
                                                     (read-string (concat prompt "："))))))
                           (when (string-empty-p text) (user-error "%s不能为空" prompt))
                           text)) prompts)))
    (if (null (cadr spec))
        (qf-matrix (car args) t)
      (atomic-change-group
        (when (use-region-p) (delete-region (region-beginning) (region-end)))
        (insert (apply #'format (cadr spec) args))))))

(defconst qf-statement-types
  '(("theorem 定理" "theorem" "thm." "h")
    ("lemma 引理" "lemma" "lem." "l")
    ("definition 定义" "definition" "def." "d")))

(defun qf-statement (choice)
  "Wrap a selection or start an empty statement, optionally followed by a proof."
  (interactive (list (completing-read "论文环境：" (append (mapcar #'car qf-statement-types)
                                                        '("proof 证明" "both 定理与证明")) nil t)))
  (let* ((both (equal choice "both 定理与证明"))
         (spec (if both (car qf-statement-types) (assoc choice qf-statement-types)))
         (env (or (cadr spec) (and (equal choice "proof 证明") "proof")
                  (user-error "请选择论文环境")))
         (label (when spec (string-trim (read-string "标签：" (nth 2 spec)))))
         (body (when (use-region-p) (buffer-substring (region-beginning) (region-end))))
         target)
    (when label
      (when (or (equal label (nth 2 spec))
                (not (string-match-p "\\`[[:alnum:]_][[:alnum:]_.:+-]*\\'" label)))
        (user-error "请填写完整标签，例如 thm.residual"))
      (save-excursion
        (save-restriction
          (widen) (goto-char (point-min))
          (when (search-forward (concat "\\label{" label "}") nil t)
            (user-error "本稿已有标签 %s" label)))))
    (atomic-change-group
      (when body (delete-region (region-beginning) (region-end)))
      (insert "\\begin{" env "}")
      (when label (insert "\\label{" label "}"))
      (insert "\n" (or body ""))
      (setq target (point))
      (unless (and body (bolp)) (insert "\n"))
      (insert "\\end{" env "}")
      (when both
        (insert "\n\\begin{proof}\n")
        (when body (setq target (point)))
        (insert "\n\\end{proof}"))
      (goto-char target))))

(defun qf-insert-reference (type)
  "Insert a reference selected from RefTeX labels of TYPE."
  (unless (bound-and-true-p reftex-mode) (user-error "请在 LaTeX 稿件中引用标签"))
  (reftex-access-scan-info t)
  (let (labels)
    (dolist (entry (symbol-value reftex-docstruct-symbol))
      (when (and (stringp (car-safe entry)) (equal (cadr entry) type))
        (push (car entry) labels)))
    (unless labels (user-error "请先在对应编号环境中添加 \\label{...}"))
    (setq labels (nreverse labels))
    (let ((label (completing-read "选择标签：" labels nil t nil nil (car labels))))
      (when (member label labels)
        (insert (if (equal type "e") "\\eqref{" "\\ref{") label "}")))))

(defun qf-eqref ()
  "Choose an equation with RefTeX and insert an amsmath reference."
  (interactive)
  (qf-insert-reference "e"))

(defun qf-reference ()
  "Choose a typed statement or equation label."
  (interactive)
  (let* ((types (append (mapcar (lambda (s) (cons (car s) (nth 3 s))) qf-statement-types)
                        '(("equation 公式" . "e"))))
         (choice (completing-read "引用类型：" types nil t)))
    (qf-insert-reference (or (cdr (assoc choice types)) (user-error "请选择引用类型")))))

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
