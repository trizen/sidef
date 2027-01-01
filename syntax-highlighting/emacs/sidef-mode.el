;;; sidef-mode.el --- Major mode for the Sidef language -*- lexical-binding: t; -*-
;; URL: https://github.com/trizen/sidef

(defvar sidef-mode-syntax-table
  (let ((table (make-syntax-table)))
    (modify-syntax-entry ?# "<" table)
    (modify-syntax-entry ?\n ">" table)
    (modify-syntax-entry ?/ ". 14" table)   ; /* ... */ but not //
    (modify-syntax-entry ?* ". 23" table)
    (modify-syntax-entry ?\" "\"" table)
    (modify-syntax-entry ?' "\"" table)
    (modify-syntax-entry ?` "\"" table)
    (modify-syntax-entry ?\\ "\\" table)
    (modify-syntax-entry ?_ "_" table)
    (dolist (c '(?+ ?- ?% ?& ?| ?< ?> ?= ?! ?~ ?^ ?? ?: ?.))
      (modify-syntax-entry c "." table))
    table))

(defun sidef--fence (pos)
  "Mark the character at POS as a string fence."
  (put-text-property pos (1+ pos) 'syntax-table (string-to-syntax "|")))

(defun sidef--code-p (pos)
  "Non-nil if POS is outside of strings and comments."
  (save-excursion (not (nth 8 (syntax-ppss pos)))))

(defun sidef-syntax-propertize (start end)
  "Handle regexes, %-quotes, magic variables and here-documents."
  (goto-char start)
  (while (re-search-forward
          (concat "\\(\\$[\"'`#]\\)"                                          ; 1: $" $' $`
                  "\\|\\(?:^\\|[=(,[{!&|?:;~]\\)[ \t]*\\(/\\)\\(?:\\\\.\\|[^/*= \t\n\\\\]\\)\\(?:\\\\.\\|[^/\\\\\n]\\)*?\\(/\\)" ; 2,3: /re/
                  "\\|%[a-zA-Z]*\\([([{<]\\)[^][(){}<>\n]*\\([])}>]\\)"          ; 4,5: %q(...)
                  "\\|<<\\(?:[-~][\"']?\\|[\"']\\)\\([A-Za-z0-9_]+\\)")     ; 6: heredoc
          end t)
    (cond
     ((match-beginning 1)
      (when (sidef--code-p (match-beginning 1))
        (put-text-property (1+ (match-beginning 1)) (match-end 1)
                           'syntax-table (string-to-syntax "."))))
     ((match-beginning 2)
      (when (sidef--code-p (match-beginning 2))
        (sidef--fence (match-beginning 2))
        (sidef--fence (match-beginning 3))))
     ((match-beginning 4)
      (when (sidef--code-p (match-beginning 0))
        (sidef--fence (match-beginning 4))
        (sidef--fence (match-beginning 5))))
     ((match-beginning 6)
      (when (sidef--code-p (match-beginning 0))
        (let ((name (match-string 6))
              (open (line-end-position)))
          (when (save-excursion
                  (re-search-forward (concat "^[ \t]*" (regexp-quote name) "$") nil t))
            (let ((close (save-excursion
                           (goto-char open)
                           (re-search-forward (concat "^[ \t]*" (regexp-quote name) "$"))
                           (1- (line-beginning-position)))))
              (when (> close open)
                (sidef--fence open)
                (sidef--fence close)
                (goto-char (1+ close)))))))))))

(defconst sidef-font-lock-keywords
  (let ((word (lambda (words)
                (concat "\\(?:^\\|[^.]\\|\\.\\.\\)\\_<" (regexp-opt words t) "\\_>"))))
    `((,(concat "\\_<\\(?:func\\|method\\)\\_>[ \t]+\\([A-Za-z_][A-Za-z0-9_:]*!?\\)") 1 font-lock-function-name-face)
      (,(concat "\\_<\\(?:class\\|module\\|struct\\|subset\\|enum\\)\\_>[ \t]+\\([A-Za-z_][A-Za-z0-9_:]*\\)") 1 font-lock-type-face)
      (,(funcall word '("if" "elsif" "else" "unless" "while" "until" "for" "foreach" "given" "when" "case" "default" "loop" "do" "return" "next" "break" "continue" "try" "catch" "gather" "take" "with" "orwith" "goto" "include" "import" "and" "or" "not" "in" "is" "var" "global" "local" "del" "has" "const" "define" "static" "func" "method" "class" "module" "struct" "subset" "enum")) 1 font-lock-keyword-face)
      (,(funcall word '("say" "print" "read" "defined" "die" "warn" "eval" "assert" "assert_eq" "assert_ne")) 1 font-lock-builtin-face)
      (,(funcall word '("true" "false" "nil" "null" "Inf" "NaN" "Infi" "NaNi" "self" "ARGV" "ARGF" "ENV" "STDIN" "STDOUT" "STDERR" "DATA" "__FILE__" "__LINE__" "__DATE__" "__TIME__")) 1 font-lock-constant-face)
      (,(funcall word '("File" "FileHandle" "Dir" "DirHandle" "Arr" "Array" "Pair" "Vec" "Vector" "Matrix" "Enumerator" "Hash" "Set" "Bag" "Str" "String" "Num" "Number" "Poly" "Polynomial" "PolyMod" "PolynomialMod" "Frac" "Fraction" "Mod" "Gauss" "Quadratic" "Quaternion" "Range" "RangeStr" "RangeString" "RangeNum" "RangeNumber" "Complex" "Math" "Pipe" "Ref" "Socket" "SocketHandle" "Bool" "Sys" "Sig" "Regex" "Regexp" "Time" "Date" "Perl" "Sidef" "Object" "Parser" "Block" "Backtick" "Lazy" "LazyMethod" "NamedParam")) 1 font-lock-type-face)
      ("\\(?:^\\|[^A-Za-z0-9_:)]\\)\\(:[A-Za-z_][A-Za-z0-9_]*\\)" 1 font-lock-constant-face)
      ("\\$\\(?:[0-9]+\\|[A-Za-z_][A-Za-z0-9_]*\\)" . font-lock-variable-name-face))))

;;;###autoload
(define-derived-mode sidef-mode prog-mode "Sidef"
  "Major mode for editing Sidef code."
  :syntax-table sidef-mode-syntax-table
  (setq-local comment-start "# ")
  (setq-local comment-end "")
  (setq-local comment-start-skip "\\(?:#+\\|/\\*+\\)[ \t]*")
  (setq-local syntax-propertize-function #'sidef-syntax-propertize)
  (setq-local font-lock-defaults '(sidef-font-lock-keywords)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.sf\\'" . sidef-mode))
;;;###autoload
(add-to-list 'interpreter-mode-alist '("sidef" . sidef-mode))

(provide 'sidef-mode)
;;; sidef-mode.el ends here
