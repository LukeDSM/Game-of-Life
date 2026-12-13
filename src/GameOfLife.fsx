open System
open System.Threading

let makeWorld w h coords =
    let world = Array2D.create h w false
    coords |> List.iter (fun pos -> world[snd pos, fst pos] <- true)
    world

let width world = Array2D.length2 world
let height world = Array2D.length1 world

let drawWorld world =
    let w = width world
    let h = height world
    let boxTop = String.replicate (w * 2 + 1) "─"

    printf "┌%s┐\n" boxTop
    for y = 0 to h - 1 do
        printf "│ "
        for x = 0 to w - 1 do
            printf "%c" (if world[y, x] then 'x' else ' ')
            if x <> w - 1 then printf " "
        printf " │\n"
    printf "└%s┘\n" boxTop

let countNeighbors world pos =
    let w = width world
    let h = height world
    let x = fst pos
    let y = snd pos
    let mutable acc = 0

    for dy = y - 1 to y + 1 do
        for dx = x - 1 to x + 1 do
            if (dy <> y || dx <> x) &&
               0 <= dy && dy <= h - 1 &&
               0 <= dx && dx <= w - 1 &&
               world[dy, dx]
            then acc <- acc + 1
    acc

let nextGen world =
    let w = width world
    let h = height world
    let newBoard = Array2D.copy world
    for y = 0 to h - 1 do
        for x = 0 to w - 1 do
            let neighbors = countNeighbors world (x, y)
            newBoard[y, x] <-
                if neighbors = 3 then true
                elif neighbors = 2 then world[y, x]
                else false
    newBoard

let play w h time coords =
    let world = makeWorld w h coords
    let rec loop i world =
        if i >= time then drawWorld world
        else
            Console.Clear()
            drawWorld world
            Thread.Sleep(250)
            loop (i + 1) (nextGen world)
    loop 0 world

play 10 10 10 [(1, 0); (2, 1); (2, 2); (1, 2); (0, 2)]
