;;; day7.el --- Solving Advent of Code 2026 Day 7    -*- lexical-binding: t; -*-

;;; Commentary:

;; text wrangling means Emacs Lisp is the best tool!

;;; Code:

(defvar aoc-test nil)

(defvar aoc-input-file)

(if aoc-test
    (setq aoc-input-file "test/day7/test_input.txt")
  (setq aoc-input-file "input_data/day7.txt"))


(defvar rgx-at
  "^\\(.*\\) is at \\(.*\\),\\(.*\\)$")

(defvar rgx-between
  "^\\(.*\\) is between \\(.*\\) and \\(.*\\)$")

(defvar rgx-from
  "^\\(.*\\) is \\(.*\\),\\(.*\\) from \\(.*\\)$")

(defun get-x (xy)
  (car xy))

(defun get-y (xy)
  (cadr xy))

(defun compute-middle-point (a b)
  (let* ((sorted (sort (list a b)))
         (min (car sorted))
         (max (cadr sorted)))
    (+ min (/ (- max min) 2))))

(defun case-between (first-object second-object)
  ;; (message "first-object: %s" first-object)
  ;; (message "From: `case-between'; second-object: %s" second-object)
  (let ((first-xy (find-xy first-object))
        (second-xy (find-xy second-object)))
    (list
     (compute-middle-point (get-x first-xy) (get-x second-xy))
     (compute-middle-point (get-y first-xy) (get-y second-xy)))))

(defun case-from (x y object)
  ;; (message "From: `case-from'; object: %s" object)
  (let ((object-xy (find-xy object)))
    (list
     (+ (string-to-number x) (get-x object-xy))
     (+ (string-to-number y) (get-y object-xy)))))

(defun find-xy (object)
  (goto-char 0)
  (re-search-forward (format "^%s is .*" object))
  ;; (message "From: `find-xy'; object: %s" object)
  (let* ((this-line (thing-at-point 'line))
         (xy (cond ((string-match rgx-at this-line)
                    (list (string-to-number
                           (match-string 2 this-line))
                          (string-to-number
                           (match-string 3 this-line))))
                   ((string-match rgx-between this-line)
                    (case-between (match-string 2 this-line)
                                  (match-string 3 this-line)))
                   ((string-match rgx-from this-line)
                    (case-from (match-string 2 this-line)
                               (match-string 3 this-line)
                               (match-string 4 this-line)))
                   (t (error "no match for %s" object) nil))))
    ;; (message "\n%s found at: %s" object xy)
    xy))

(defun aoc-day-7 (object input-file
                         &optional expected-coordinate-string)
  (with-temp-buffer
    (insert-file-contents-literally aoc-input-file)
    (let* ((object "SHOVEL")
           (found (find-xy object))
           (expected expected-coordinate-string)
           (formatted (format
                       "%s,%s" (get-x found) (get-y found))))
      (message "%s found at: %s"
               object formatted)
      (if expected
          (if (equal formatted expected)
              (message "expected matches formatted")
            (error (message
                    "ERROR! %s found at: %s but expected at: %s"
                    object formatted expected)))))))

(defvar expected-coordinate-string
  (if aoc-test
      "10185,13797"
    "17517,15487"))

(aoc-day-7 "SHOVEL" aoc-input-file expected-coordinate-string)

(provide 'day7)
;;; day7.el ends here
