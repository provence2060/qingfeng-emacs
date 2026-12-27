;;; qf-home.el --- Keyboard-first mathematics workbench  -*- lexical-binding: t; -*-

(require 'button)
(defvar qf-vault)
(defvar qf-home-links nil "Local (TITLE . RELATIVE-PATH) shortcuts under `qf-vault'.")
(defvar qf-root)
(defvar qf-cache)
(defvar qf-map)

(define-derived-mode qf-home-mode special-mode "清风"
  "Navigate the workbench without a mouse."
  (keymap-local-set "TAB" #'forward-button)
  (keymap-local-set "<backtab>" #'backward-button)
  (setq-local mode-line-format '("  清风  1.5   ·   TAB 选择   RET 打开   C-g 取消")))

(defun qf-demo ()
  "Open a new editable copy, never edit the shipped example."
  (interactive)
  (qf-example-copy "example.tex" "特征值-"))

(defun qf-jinling ()
  "Open a fresh 16:9 Jinling example without touching the theme repository."
  (interactive)
  (qf-example-copy "jinling.tex" "金陵-")
  (message "金陵练习稿：保存后 C-c q b 编译，C-c q y 同步预览"))

(defun qf-paper-demo ()
  "Create a private two-file paper exercise in its own directory."
  (interactive)
  (let ((dir (make-temp-file (expand-file-name "论文-" qf-cache) t)))
    (dolist (name '("paper.tex" "references.bib"))
      (copy-file (expand-file-name name qf-root) (expand-file-name name dir)))
    (qf-open-example (expand-file-name "paper.tex" dir))
    (message "论文练习稿：C-c q I 查同目录书目，C-c q T 写定理，C-c q X 引用")))

(defun qf-lab-demo ()
  "Open a private copy of the same linear system in one of three languages."
  (interactive)
  (let* ((choices '(("Python" . "py") ("R" . "R") ("Julia" . "jl")))
         (name (completing-read "数值算例：" choices nil t nil nil "Python"))
         (ext (cdr (assoc name choices))))
    (unless ext (user-error "请选择 Python、R 或 Julia"))
    (qf-example-copy (concat "examples/solve." ext) "实验-")
    (message "%s" "C-c q R 运行第一段，再移到第二个 # %% 运行求解；C-c q K 结束")))

(defun qf-open-example (file)
  (find-file file)
  (goto-char (point-min))
  (when (equal (file-name-extension file) "tex")
    (search-forward "% 在下一空行")
    (forward-line 1)))

(defun qf-example-copy (template prefix)
  (let ((file (make-temp-file (expand-file-name prefix qf-cache) nil
                              (file-name-extension template t))))
    (with-temp-buffer
      (insert-file-contents (expand-file-name template qf-root))
      (write-region (point-min) (point-max) file nil 'silent))
    (qf-open-example file)))

(defun qf-draft-p (file)
  (and (not (file-symlink-p file))
       (not (file-symlink-p (directory-file-name (file-name-directory file))))
       (file-regular-p file) (file-readable-p file)))

(defun qf-resume-demo ()
  "Visit a saved exercise copy, newest first, without creating a file."
  (interactive)
  (let* ((papers (mapcar (lambda (dir) (expand-file-name "paper.tex" dir))
                         (directory-files qf-cache t "\\`论文-[[:alnum:]]+\\'")))
         (files (seq-filter #'qf-draft-p
                            (append papers
                                    (directory-files qf-cache t "\\`实验-[[:alnum:]]+\\.\\(?:py\\|R\\|jl\\)\\'")
                                    (directory-files qf-cache t "\\`\\(?:特征值\\|金陵\\)-[[:alnum:]]+\\.tex\\'"))))
         (choices (mapcar
                   (lambda (file)
                     (let ((mtime (file-attribute-modification-time (file-attributes file))))
                       (cons (concat (format-time-string "%Y-%m-%d %H:%M  " mtime)
                                     (file-relative-name file qf-cache)) file)))
                   (sort files #'file-newer-than-file-p))))
    (unless choices (user-error "没有已保存的练习稿，按 C-c q e 新建"))
    (let* ((label (completing-read "找回练习稿：" choices nil t nil nil (caar choices)))
           (file (cdr (assoc label choices))))
      (unless (and file (qf-draft-p file)) (user-error "练习稿已移动或不可读"))
      (find-file file))))

(defun qf-read-note (relative)
  (unless qf-vault (user-error "请先设置 qf-vault"))
  (let ((file (expand-file-name relative qf-vault)))
    (unless (file-regular-p file) (user-error "请检查 qf-vault：%s" file))
    (find-file file)))

(defun qf-home-action (key title)
  "Render a link using the same command as the C-c q KEY binding."
  (insert (propertize key 'face 'font-lock-keyword-face) "  ")
  (insert-text-button title 'follow-link t
                      'action (lambda (_) (call-interactively (keymap-lookup qf-map key)))))

(defun qf-home-row (&rest cells)
  "Align short key descriptions in four columns."
  (insert "   ")
  (while cells
    (let ((cell (pop cells)))
      (insert (propertize (substring cell 0 1) 'face 'font-lock-keyword-face)
              (substring cell 1))
      (when cells (insert (make-string (max 1 (- 16 (string-width cell))) ?\s)))))
  (insert "\n"))

(defun qf-home ()
  "Return the start buffer; show it when called interactively."
  (interactive)
  (let ((buf (get-buffer-create "*清风*")) (dir default-directory))
    (with-current-buffer buf
      (qf-home-mode)
      (setq-local default-directory dir)
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (propertize "\n  清风数学工作台" 'face '(:inherit font-lock-function-name-face :height 1.3 :weight bold))
                (propertize "    Qingfeng Emacs  /  1.5\n" 'face 'shadow)
                (propertize "   Close the world. Open the nExt.\n\n" 'face 'shadow)
                "   按 C-c q 后接下列单键，或点击链接。\n\n   ")
        (qf-home-action "e" "新建例题副本") (insert "     ")
        (qf-home-action "h" "找回练习稿") (insert "       ")
        (qf-home-action "u" "最近文件") (insert "\n   ")
        (qf-home-action "w" "切换缓冲区") (insert "       ")
        (qf-home-action "/" "查找匹配行") (insert "       ")
        (qf-home-action "c" "明暗切换")
        (insert (propertize "\n\n   讲义与课堂\n" 'face 'bold)
                "   lt / lx / zt + TAB   例题 / 练习 / 真题\n")
        (qf-home-row "z 拼音·数字选字" "m 插入矩阵" "t 选择模板" "n 跳到解答")
        (qf-home-row "= 常用公式" "x 引用公式" "y 同步预览" "B 金陵练习")
        (qf-home-row "b 编译主稿" "j 下一处错误" "p 预览 PDF" "? 回工作台")
        (insert "   C-x C-= 放大      C-x C-- 缩小      C-x C-0 还原\n"
                (propertize "\n   研究与项目\n" 'face 'bold))
        (qf-home-row "I 查书目" "T 定理与证明" "X 分类引用" "P 论文练习")
        (qf-home-row "i 插入引用" "v 查看出处" "l 打开论文" "k 阅读笔记")
        (insert "\n   ") (qf-home-action "E" "数值算例副本")
        (insert "   Python / R / Julia\n")
        (qf-home-row "R 运行实验段" "C 控制台" "K 结束实验" "L 复制矩阵")
        (qf-home-row "f 找文件" "g 搜项目" "s 版本状态" "r 运行脚本")
        (qf-home-row "o 本地笔记" "a 提问草稿（仅本地，不发送）")
        (insert "\n   ")
        (insert-text-button "操作指南与回退" 'follow-link t
                            'action (lambda (_) (find-file (expand-file-name "README.md" qf-root))))
        (insert (propertize "     C-x C-f 打开    C-x C-s 保存\n" 'face 'shadow))
        (dolist (item qf-home-links)
          (let ((path (cdr item)))
            (insert "   ")
            (insert-text-button (car item) 'follow-link t 'action (lambda (_) (qf-read-note path)))
            (insert "\n")))
        (goto-char (point-min))))
    (when (called-interactively-p 'interactive) (switch-to-buffer buf))
    buf))

(provide 'qf-home)
