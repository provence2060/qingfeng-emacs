;;; qf-work.el --- Local builds, experiments and handoff  -*- lexical-binding: t; -*-

(require 'compile)
(require 'qf-platform)
(defvar qf-cache)
(defvar qf-beamer-directory nil "Local directory containing beamerthemejinling.sty and qfcore.sty.")

(defun qf-note ()
  "Visit an existing daily-vault file without indexing the vault at startup."
  (interactive)
  (unless (and qf-vault (file-directory-p qf-vault)) (user-error "未找到日用库，请设置 qf-vault"))
  (find-file (read-file-name "本地笔记：" qf-vault nil t)))

(defun qf-source ()
  (unless (and buffer-file-name (not (file-remote-p buffer-file-name))
               (file-regular-p buffer-file-name) (not (buffer-modified-p)))
    (user-error "请先保存本机文件（C-x C-s）"))
  buffer-file-name)

(defun qf-command (file args)
  (unless (executable-find (car args)) (user-error "没有找到 %s" (car args)))
  (let ((default-directory (file-name-directory file))
        (command (mapconcat #'shell-quote-argument args " ")))
    (when (yes-or-no-p (format "只运行可信源文件。执行 %s？" command))
      (compilation-start command))))

(defconst qf-lab-languages
  '(("py" "Python" "core" "python" "-B")
    ("r" "R" "stats-r" "Rscript" "--vanilla")
    ("jl" "Julia" "julia")))

(defun qf-lab-language (file)
  (or (assoc (downcase (or (file-name-extension file) "")) qf-lab-languages)
      (user-error "请打开 .py、.R 或 .jl 文件")))

(defun qf-run ()
  "Run the saved file in its own MathLab environment."
  (interactive)
  (let* ((file (qf-source)) (args (cddr (qf-lab-language file))))
    (qf-command file (append (list qf-lab) args (list file)))))

(defun qf-output-dir (file)
  (expand-file-name (concat "tex/" (secure-hash 'sha256 (file-truename file)) "/") qf-cache))

(defun qf-preview-pdf (file)
  "Locate the cached PDF for a saved TeX master."
  (let ((pdf (expand-file-name (concat (file-name-base file) ".pdf") (qf-output-dir file))))
    (unless (and (file-regular-p pdf) (not (file-newer-than-file-p file pdf)))
      (user-error "请先用 C-c q b 重新编译主稿"))
    pdf))

(defun qf-tex-environment ()
  "Use the configured theme directory only for a Jinling compilation."
  (when (and qf-beamer-directory
             (save-excursion
               (goto-char (point-min))
               (re-search-forward "^[ \t]*\\\\usetheme\\(?:\\[[^]]*\\]\\)?{jinling}" nil t)))
    (let ((dir (expand-file-name qf-beamer-directory)))
      (unless (and (not (file-remote-p dir))
                   (file-regular-p (expand-file-name "beamerthemejinling.sty" dir))
                   (file-regular-p (expand-file-name "qfcore.sty" dir)))
        (user-error "请检查 qf-beamer-directory 中的金陵主题和 qfcore.sty"))
      (setenv "TEXINPUTS" (concat dir path-separator (getenv "TEXINPUTS"))))))

(defun qf-build ()
  "Compile the saved master file with XeLaTeX outside the source tree."
  (interactive)
  (let* ((file (qf-source)) (dir (qf-output-dir file))
         (process-environment (copy-sequence process-environment)))
    (unless (equal (file-name-extension file) "tex") (user-error "请在 .tex 主稿中编译"))
    (unless (executable-find "xelatex") (user-error "没有找到 XeLaTeX"))
    (qf-tex-environment)
    (make-directory dir t)
    (qf-command file (list "latexmk" "-norc" "-xelatex" "-synctex=1" "-halt-on-error"
                           "-file-line-error" "-interaction=nonstopmode" "-no-shell-escape"
                           (concat "-outdir=" (directory-file-name dir)) file))))

(defun qf-pdf ()
  (interactive)
  (qf-open-external (qf-preview-pdf (qf-source))))

(defun qf-ai-draft (goal)
  "Prepare a local, unsent review request. Include text only for an active region."
  (interactive "s希望 AI 帮你解决什么问题？ ")
  (let ((excerpt (and (use-region-p) (buffer-substring-no-properties (region-beginning) (region-end))))
        (mode major-mode))
    (pop-to-buffer (generate-new-buffer "*清风·提问草稿*"))
    (text-mode)
    (setq-local buffer-offer-save nil)
    (auto-save-mode -1)
    (insert "任务：" goal "\n环境：" (symbol-name system-type) " / Emacs " emacs-version
            " / " (symbol-name mode) "\n"
            (cond ((memq mode '(latex-mode LaTeX-mode))
                   "检查数学条件、公式引用和中文 XeLaTeX 兼容性，保留原有教学环境。")
                  ((memq mode '(emacs-lisp-mode lisp-interaction-mode))
                   "给出最小改动、启动性能验证与撤销方法，避免启动时联网。")
                  (t "请给出可复算的小例子，说明误差度量、残差与适用条件。"))
            "\n先指出需要核实的假设，再给出最小修改和验证方法。\n"
            (if excerpt (concat "\n选段：\n" excerpt) ""))
    (goto-char (point-min))
    (message "草稿只在本机；请自行核对脱敏后决定是否交给 Codex 或 ZCode。")))

(provide 'qf-work)
