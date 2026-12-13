#lang racket

(struct world (width height contents) #:transparent)

(define (pos wrld x y)
  (+ x (* (world-width wrld) y)))

(define (make-world w h . initial-cells)
  (define wrld (world w h (make-vector (* w h) #f)))
    (for ([coord initial-cells])
      (vector-set! (world-contents wrld)
                   (pos wrld (first coord) (second coord))
                   #t))
  wrld)

(define (get-cell wrld x y)
  (vector-ref (world-contents wrld)
              (pos wrld x y)))

(define (display-world wrld)
  (define w (world-width wrld))
  (for ([y (world-height wrld)])
    (for ([x w])
      (if (get-cell wrld x y)
          (display #\#)
          (display #\space))
      (unless (= x (- w 1))
        (display #\space)))
    (display #\newline)))

(define (neighbors wrld x y)
  (define w (world-width wrld))
  (define h (world-height wrld))
  (define acc 0)
  (for* ([dy (in-range (- y 1) (+ y 2))]
         [dx (in-range (- x 1) (+ x 2))])
    (when (and (or (not (= dy y)) (not (= dx x)))
               (<= 0 dy (- h 1))
               (<= 0 dx (- w 1))
               (get-cell wrld dx dy))
      (set! acc (+ acc 1))))
  acc)

(define (advance wrld)
  (define temp (struct-copy world wrld
                            [contents (vector-copy (world-contents wrld))]))
  (for* ([y (world-height wrld)]
         [x (world-width wrld)])
      (define nb (neighbors temp x y))
      (vector-set! (world-contents wrld)
                   (pos wrld x y)
                   (cond [(= nb 3) #t]
                         [(= nb 2) (get-cell wrld x y)]
                         [else #f]))))

(define (play w h gens . initial-cells)
  (define wrld (apply make-world w h initial-cells))
  (for ([_ gens])
    (display "\033[2J\033[H")
    (flush-output)
    (display-world wrld)
    (sleep 0.25)
    (advance wrld)))

(play 10 10 32 '(1 0) '(2 1) '(2 2) '(1 2) '(0 2))
