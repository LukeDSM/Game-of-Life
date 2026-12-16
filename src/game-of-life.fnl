(local socket (require :socket))

(fn make-table [len initial-value]
  (local tb [])
  (for [i 1 len]
    (set (. tb i) initial-value))
  tb)

(fn make-world [w h ...]
  (local world [])
  (for [y 1 h]
    (set (. world y) (make-table w false)))
  (each [_ coords (ipairs [...])]
    (local x (. coords 1))
    (local y (. coords 2))
    (set (. world y x) true))
  world)

(fn width [world]
  (length (. world 1)))

(fn height [world]
  (length world))

(fn print-world [world]
  (local w (width world))
  (local h (height world))
  (for [y 1 h]
    (for [x 1 w]
      (if (. world y x)
          (io.write "#")
          (io.write "-"))
      (if (not= x w)
          (io.write " ")
          (print)))))

(fn get-neighbors [world x y]
  (var acc 0)
  (for [dy (- y 1) (+ y 1)]
    (for [dx (- x 1) (+ x 1)]
      (when (and (or (not= dy y) (not= dx x))
                 (<= 1 dy (height world))
                 (<= 1 dx (width world))
                 (. world dy dx))
        (set acc (+ acc 1)))))
  acc)

(fn next-gen [world]
  (local w (width world))
  (local h (height world))
  (local new (make-world w h))
  (for [y 1 h]
    (for [x 1 w]
      (local nb (get-neighbors world x y))
      (set (. new y x)
           (if (= nb 3)
               true
               (= nb 2)
               (. world y x)
               false))))
  new)

(fn play [w h gens ...]
  (var world (make-world w h ...))
  (for [_ 1 gens]
    (io.write "\27[2J\27[H")
    (io.flush)
    (print-world world)
    (socket.sleep 0.25)
    (set world (next-gen world))))

    (play 10 10 32 [2 1] [3 2] [3 3] [2 3] [1 3])
