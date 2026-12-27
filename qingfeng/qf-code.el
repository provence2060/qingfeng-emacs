;;; qf-code.el --- Offline syntax for MathLab scripts  -*- lexical-binding: t; -*-

(defconst qf-code-keywords
  `((,(regexp-opt '("function" "return" "if" "else" "elseif" "for" "in" "while"
                    "break" "next" "continue" "repeat" "end" "begin" "using" "import"
                    "struct" "module" "let" "local" "global" "const" "try" "catch"
                    "finally" "do" "where") 'symbols) . font-lock-keyword-face)
    (,(regexp-opt '("TRUE" "FALSE" "NULL" "NA" "Inf" "NaN" "true" "false" "nothing")
                  'symbols) . font-lock-constant-face)
    ("\\_<\\([[:alpha:]_][[:alnum:]_.!]*\\)[ \t]*(" 1 font-lock-function-name-face)))

(define-derived-mode qf-code-mode prog-mode "MathLab"
  "Basic comments and highlighting, not an interpreter or language server."
  (modify-syntax-entry ?# "<")
  (modify-syntax-entry ?\n ">")
  (modify-syntax-entry ?_ "w")
  (setq-local comment-start "# " comment-end ""
              font-lock-defaults '(qf-code-keywords)
              indent-line-function #'indent-relative))

(define-derived-mode qf-r-mode qf-code-mode "R·轻量"
  (modify-syntax-entry ?' "\""))
(define-derived-mode qf-julia-mode qf-code-mode "Julia·轻量")

(provide 'qf-code)
