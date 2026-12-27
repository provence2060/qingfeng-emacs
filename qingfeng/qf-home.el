;;; qf-home.el --- A small keyboard-first successor to init-dashboard  -*- lexical-binding: t; -*-

(require 'button)
(defvar qf-vault)
(defvar qf-home-links nil "Local (TITLE . RELATIVE-PATH) shortcuts under `qf-vault'.")
(defvar qf-root)
(defvar qf-cache)

(define-derived-mode qf-home-mode special-mode "清风"
  "Navigate the workbench without a mouse."
  (keymap-local-set "TAB" #'forward-button)
  (keymap-local-set "<backtab>" #'backward-button))

(defun qf-demo ()
  "Open a new editable copy, never edit the shipped example."
  (interactive)
  (let ((file (make-temp-file (expand-file-name "特征值-" qf-cache) nil ".tex")))
    (with-temp-buffer
      (insert-file-contents (expand-file-name "example.tex" qf-root))
      (write-region (point-min) (point-max) file nil 'silent))
    (find-file file)
    (goto-char (point-min))
    (search-forward "% 在下一空行")
    (forward-line 1)))
(defun qf-read-note (relative)
  (let ((file (expand-file-name relative qf-vault)))
    (unless (file-regular-p file) (user-error "请检查 qf-vault：%s" file))
    (find-file file)))

(defun qf-home ()
  "Return the start buffer; show it when called interactively."
  (interactive)
  (let ((buf (get-buffer-create "*清风*")))
    (with-current-buffer buf
      (qf-home-mode)
      (setq-local truncate-lines nil)
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert (propertize "\n  Qingfeng Emacs   /   清风数学工作台\n" 'face '(:height 1.4 :weight bold))
                (propertize "  Close the world. Open the nExt.\n\n" 'face 'shadow)
                "  C-x C-f  打开文件      C-x C-s  保存      C-g  取消\n"
                "  C-c q    稍停看菜单    C-c q ?  回到这里\n\n    ")
        (insert-text-button "第一次试用：打开特征值例题副本  C-c q e" 'follow-link t
                            'action (lambda (_) (qf-demo)))
        (insert "\n\n  LaTeX    lt / lx / zt + TAB    例题 / 练习 / 真题\n"
                "           C-c q n  跳到解答     C-c q m  插入矩阵\n"
                "           C-c q t  选择模板     C-c q j  下一处错误\n"
                "           C-c q b  编译主稿     C-c q p  打开预览 PDF\n"
                "           C-c q i  文献引用     C-c q v  查看引用出处\n\n"
                "  文献     C-c q l  打开论文     C-c q k  阅读笔记（按引用键）\n\n"
                "  实验     C-c q r  运行可信的 Python、R 或 Julia 文件\n"
                "  项目     C-c q f  找文件       C-c q g  搜索正文\n"
                "  协作     C-c q a  本地提问草稿（不发送）\n\n"
                "  笔记     C-c q o  打开本地笔记\n\n")
        (dolist (item qf-home-links)
          (let ((path (cdr item)))
            (insert "    ")
            (insert-text-button (car item) 'follow-link t
                                'action (lambda (_) (qf-read-note path)))
            (insert "\n")))
        (insert "\n    ")
        (insert-text-button "打开使用说明与回退方法" 'follow-link t
                            'action (lambda (_) (find-file (expand-file-name "README.md" qf-root))))
        (insert "     TAB 选链接，回车打开\n")
        (goto-char (point-min))))
    (when (called-interactively-p 'interactive) (switch-to-buffer buf))
    buf))

(provide 'qf-home)
