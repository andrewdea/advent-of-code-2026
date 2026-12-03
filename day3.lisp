;; NOTES and LESSONS LEARNED
;;
;; on Common Lisp:
;; I love working in Lisp in a well-constructed environment, and while
;; my SLIME setup is pretty bare bones it's already quite easy to find
;; documentation and description for functions, evaluating parts of
;; the file on the fly as I'm working on it, etc.
;; It's a bit weird to be using Common Lisp after mostly working in
;; Emacs Lisp, as some conveniences aren't there and some equivalent
;; functions have different names (eg `every' vs `all').
;; The expressivity of the language makes it fairly easy to tackle a
;; problem from all directions at once, drafting an outer loop while
;; breaking down the low-level operations to get a good grasp of what
;; data/information needs to be passed around at which point etc.
;;
;; On the problem/algorithm:
;; BIG O: O(n^2),
;; where n is the total number of characters in the input.
;;
;; Second star:
;; probably don't have time to work on this today, but:
;; enhance check-square:
;; current implementation becomes check-straight-square
;; check-oblique-square checks diagonal distances too
;; and check-square calls both
;;
;; check-oblique-square needs guardrails to make sure we don't go out
;; of bounds.
;; 


(require :uiop)

(defun main (grid &optional side-len)
  "Count the number of 'squares' found in GRID.
A square is four equidistant corners of hashtag characters"
  (let* ((width (or side-len (length (nth 0 grid))))
         (height width)
         (result 0))
    (loop for height-index from 0 to (- height 1) do
      (loop for width-index from 0 to (- width 1) do
        (when (is-hashtag (grid-get grid 
                                    width-index
                                    height-index))
          (incf result
                (count-all-squares-from-point
                 grid
                 width-index
                 height-index)))))
    result))

(defun count-all-squares-from-point (grid
                                     start-width-index
                                     start-height-index
                                     &optional side-len)
  "Iterate through the rest of the grid.
For each subsequent character:
 check if it is a hashtag and if the remaining corners are hashtags.
Return the count of squares found."
  (let* ((width (or side-len (length (nth 0 grid))))
         (height width)
         (count 0))
    (loop
      for offset from 1 to (min
                            (- width start-width-index 1)
                            (- height start-height-index 1))
      do
        (when
            (check-square grid
                          start-width-index
                          start-height-index
                          offset)
          (incf count)))
    count))

(defun check-square (grid
                     start-width-index
                     start-height-index
                     offset)
  "Check if the three characters forming a square of side OFFSET from
                     the current position are all hashtags."
  ;; TODO a macro could be cool here?
  ;; NOTE we use 'and' here, ensuring that the operation stops at the
  ;; first false found.
  (and
   (is-hashtag (top-right-corner grid
                              start-width-index
                              start-height-index
                              offset))
   (is-hashtag (bottom-left-corner grid
                              start-width-index
                              start-height-index
                              offset))
   (is-hashtag (bottom-right-corner grid
                              start-width-index
                              start-height-index
                              offset))))


(defun top-right-corner (grid
                      start-width-index
                      start-height-index
                      offset)
  (grid-get grid
            (+ offset start-width-index)
            start-height-index))

(defun bottom-left-corner (grid
                      start-width-index
                      start-height-index
                      offset)
  (grid-get grid
            start-width-index
            (+ offset start-height-index)))

(defun bottom-right-corner (grid
                      start-width-index
                      start-height-index
                      offset)
  (grid-get grid
            (+ offset start-width-index)
            (+ offset start-height-index)))


(defun grid-get (grid width-index height-index)
  (aref (nth height-index grid) width-index))

(defun is-hashtag (element)
  (equal element #\#))


(defparameter grid
   (uiop:read-file-lines
    "input_data/day3.txt")
  "List of strings. Each character is either a dot or a hashtag.")

;; entry point:
(print (main grid))
