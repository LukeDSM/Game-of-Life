local socket = require("socket") -- stupid

local function make_table(len, initial_value)
    local tb = {}
    for i = 1, len do
        tb[i] = initial_value
    end
    return tb
end

local function make_world(w, h, ...)
    local world = {}
    for y = 1, h do
        world[y] = make_table(w, false)
    end

    for _, coords in ipairs({...}) do
        local x = coords[1]
        local y = coords[2]
        world[y][x] = true
    end

    return world
end

local function width(world)
    return #world[1]
end

local function height(world)
    return #world
end

local function print_world(world)
    local w = width(world)
    local h = height(world)
    for y = 1, h do
        for x = 1, w do
            if world[y][x] then
                io.write("#")
            else
                io.write("-")
            end
            if x ~= w then
                io.write(" ")
            else
                print()
            end
        end
    end
end

local function get_neighbors(world, x, y)
    local acc = 0

    for dy = y - 1, y + 1 do
        for dx = x - 1, x + 1 do
            if (dy ~= y or dx ~= x)
               and 1 <= dy and dy <= height(world)
               and 1 <= dx and dx <= width(world)
               and world[dy][dx]
            then
                acc = acc + 1
            end
        end
    end
    return acc
end

local function next_gen(world)
    local w = width(world)
    local h = height(world)
    local new = make_world(w, h)

    for y = 1, h do
        for x = 1, w do
            local nb = get_neighbors(world, x, y)
            if nb == 3 then
                new[y][x] = true
            elseif nb == 2 then
                new[y][x] = world[y][x]
            else
                new[y][x] = false
            end
        end
    end
    return new
end

local function play(w, h, gens, ...)
    local world = make_world(w, h, ...)
    for _ = 1, gens do
        io.write("\27[2J\27[H")
        io.flush()
        print_world(world)
        socket.sleep(0.25)
        world = next_gen(world)
    end
end

play(10, 10, 32, {2, 1}, {3, 2}, {3, 3}, {2, 3}, {1, 3})
