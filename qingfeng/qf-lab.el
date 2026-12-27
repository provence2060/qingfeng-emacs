;;; qf-lab.el --- Per-script numerical experiments  -*- lexical-binding: t; -*-

(require 'comint)
(require 'hex-util)
(require 'qf-work)
(defvar qf-root)
(declare-function qf-matrix "qf-math" (input &optional determinant))

(defvar-local qf-lab-buffer nil "Console owned by this script buffer.")
(defvar-local qf-lab-file nil "Source file at console creation.")
(defvar-local qf-lab-busy nil)
(defvar-local qf-lab-token nil)
(defvar-local qf-lab-tail "")
(defconst qf-lab-divider "^[ \t]*# %%[ \t]*$")

(defun qf-lab-range ()
  "Return (START END KIND) for the active selection, marked cell or line."
  (save-excursion
    (cond
     ((use-region-p) (list (region-beginning) (region-end) "选区"))
     ((save-excursion (goto-char (point-min)) (re-search-forward qf-lab-divider nil t))
      (end-of-line)
      (if (re-search-backward qf-lab-divider nil t) (forward-line 1) (goto-char (point-min)))
      (list (point) (if (re-search-forward qf-lab-divider nil t) (match-beginning 0) (point-max)) "实验段"))
     (t (list (line-beginning-position) (line-end-position) "当前行")))))

(defun qf-lab-source ()
  (unless (and buffer-file-name (not (file-remote-p buffer-file-name))
               (file-regular-p buffer-file-name))
    (user-error "请打开已在本机创建的 .py、.R 或 .jl 脚本"))
  (qf-lab-language buffer-file-name))

(defun qf-lab-partial-marker (data)
  "Return the start of DATA's longest suffix matching a marker prefix."
  ;; The separator occurs exactly once per marker. Inspect at most one marker's worth.
  (let ((start (string-match "\036[^\036]*\\'" data
                             (max 0 (- (length data) (length qf-lab-token))))))
    (and start (string-prefix-p (substring data start) qf-lab-token) start)))

(defun qf-lab-filter (text)
  "Translate the end marker even when process output splits it across reads."
  (let* ((data (concat qf-lab-tail text))
         (complete (string-match (regexp-quote qf-lab-token) data))
         (partial (and (not complete) (qf-lab-partial-marker data))))
    (setq qf-lab-tail "")
    (cond
     (complete
      (setq qf-lab-busy nil)
      (replace-match "\nqf> " t t data))
     (partial
      (setq qf-lab-tail (substring data partial))
      (substring data 0 partial))
     (t data))))

(defun qf-lab-send (process code)
  "Send one multiline submission through the local process pipe."
  (when qf-lab-busy (user-error "上一段仍在计算，等待 qf> 或用 C-c q K 结束"))
  (unless (process-live-p process) (user-error "进程已结束，请从脚本重新启动"))
  (let ((line (concat (encode-hex-string (encode-coding-string code 'utf-8-unix)) "\n")))
    (setq qf-lab-busy t)
    (condition-case err
        (process-send-string process line)
      (error (setq qf-lab-busy nil) (signal (car err) (cdr err))))))

(defun qf-lab-finished (process event)
  "Leave a readable transcript even if the interpreter died mid-submission."
  (when (and (not (process-live-p process)) (buffer-live-p (process-buffer process)))
    (with-current-buffer (process-buffer process)
      (let ((inhibit-read-only t))
        (save-excursion
          (goto-char (point-max))
          (insert qf-lab-tail "\n实验已结束（" (string-trim event) "），从脚本按 C-c q R 可重新开始。\n")))
      (setq qf-lab-busy nil qf-lab-tail ""))))

(defun qf-lab-return ()
  (interactive)
  (unless (comint-check-proc (current-buffer)) (user-error "实验已结束，请从脚本重新启动"))
  (when qf-lab-busy (user-error "仍在计算，请等待 qf>"))
  (comint-send-input))

(define-derived-mode qf-lab-mode comint-mode "清风实验"
  "Enter one calculation with RET. C-c q K stops the interpreter."
  (setq-local comint-prompt-regexp "^qf> " comint-prompt-read-only t
              comint-input-sender #'qf-lab-send comint-input-ring-file-name nil)
  (keymap-local-set "RET" #'qf-lab-return)
  (add-hook 'comint-preoutput-filter-functions #'qf-lab-filter nil t))

(defun qf-lab-start (language)
  "Create a fresh interpreter for the current script, after confirmation."
  (let* ((file buffer-file-name) (ext (car language))
         (driver (expand-file-name (concat "lab/console." (if (equal ext "r") "R" ext)) qf-root))
         (program (and (not (file-remote-p qf-lab)) (executable-find qf-lab)))
         (name (format "*清风·%s·%s*" (cadr language) (buffer-name)))
         (process-connection-type nil))
    (unless program (user-error "请检查本机 MathLab 启动器 qf-lab"))
    (unless (file-readable-p driver) (user-error "缺少实验控制台程序：%s" driver))
    (let ((console (generate-new-buffer name)))
      (condition-case err
          (with-current-buffer console
            (setq default-directory (file-name-directory file))
            (qf-lab-mode)
            (setq qf-lab-file file qf-lab-token (format "\036qf-%x" (random most-positive-fixnum)))
            (insert (format "仅运行可信代码 · %s · RET 计算 · C-c q K 结束\nqf> " file))
            (comint-exec console name program nil
                         (append (cddr language) (when (equal ext "py") '("-I" "-u"))
                                 (list driver qf-lab-token)))
            (let ((proc (get-buffer-process console)))
              (set-process-sentinel proc #'qf-lab-finished)
              (set-process-coding-system proc 'utf-8-unix 'utf-8-unix)))
        (error (kill-buffer console) (signal (car err) (cdr err))))
      (setq qf-lab-buffer console))))

(defun qf-lab-current ()
  (when (and (buffer-live-p qf-lab-buffer) (comint-check-proc qf-lab-buffer))
    (unless (equal buffer-file-name (buffer-local-value 'qf-lab-file qf-lab-buffer))
      (user-error "脚本已改名，请先用 C-c q K 结束旧会话"))
    qf-lab-buffer))

(defun qf-lab-console ()
  "Show or start this script's interactive console."
  (interactive)
  (let* ((language (qf-lab-source))
         (console (or (qf-lab-current)
                      (and (yes-or-no-p (format "为可信脚本 %s 启动 %s 控制台？"
                                                buffer-file-name (cadr language)))
                           (qf-lab-start language)))))
    (when console (pop-to-buffer console))))

(defun qf-lab-run ()
  "Confirm and evaluate a selection, marked cell or single line without saving."
  (interactive)
  (let* ((language (qf-lab-source)) (console (qf-lab-current))
         (range (qf-lab-range)) (beg (car range)) (end (cadr range))
         (code (buffer-substring-no-properties beg end))
         (info (format "%s %s 第%d–%d行（%s%s）" (cadr language) buffer-file-name
                       (line-number-at-pos beg t) (line-number-at-pos (max beg (1- end)) t)
                       (nth 2 range) (if (buffer-modified-p) "，未保存" ""))))
    (when (string-blank-p code) (user-error "选中的实验段为空"))
    (when (and console (buffer-local-value 'qf-lab-busy console)) (user-error "上一段仍在计算"))
    (when (yes-or-no-p (concat "只执行可信代码。运行 " info "？"))
      (unless console (setq console (qf-lab-start language)))
      (with-current-buffer console
        (let ((proc (get-buffer-process console)))
          (when (< (process-mark proc) (point-max)) (user-error "请先提交或清除控制台中的输入"))
          (comint-output-filter proc (concat info "\n"))
          (qf-lab-send proc code)))
      (display-buffer console))))

(defun qf-lab-stop ()
  "End the interpreter from its source or console; keep the transcript."
  (interactive)
  (let* ((console (if (derived-mode-p 'qf-lab-mode) (current-buffer) qf-lab-buffer))
         (proc (and (buffer-live-p console) (get-buffer-process console))))
    (unless (process-live-p proc) (user-error "没有正在运行的实验"))
    (when (yes-or-no-p (format "结束 %s 并丢弃会话变量？" (buffer-name console)))
      (delete-process proc))))

(defun qf-lab-copy-matrix ()
  "Copy a selected whitespace-separated numeric table as a LaTeX bmatrix."
  (interactive)
  (unless (use-region-p) (user-error "请先选中纯数值表"))
  (let* ((text (string-trim (buffer-substring-no-properties (region-beginning) (region-end))))
         (number "\\`[+-]?\\(?:[0-9]+\\(?:\\.[0-9]*\\)?\\|\\.[0-9]+\\)\\(?:[eE][+-]?[0-9]+\\)?\\'"))
    (unless (and (not (string-empty-p text))
                 (seq-every-p (lambda (cell) (string-match-p number cell))
                              (split-string text "[ \t\n]+" t)))
      (user-error "只接受空白分列的实数表，请去掉表头、括号和行号"))
    (kill-new (with-temp-buffer (qf-matrix text) (buffer-string)))
    (message "已复制 bmatrix，请在 LaTeX 数学环境中用 C-y 粘贴")))

(provide 'qf-lab)
