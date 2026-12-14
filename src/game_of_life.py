import copy
import time

class World:
    def __init__(self, w, h, set_cells):
        self.width = w
        self.height = h
        self.contents = [False] * (w * h)
        for x, y in set_cells:
            self.set(x, y, True)

    def pos(self, x, y):
        return self.width * y + x

    def cell(self, x, y):
        return self.contents[self.pos(x, y)]

    def set(self, x, y, val):
        self.contents[self.pos(x, y)] = val

    def neighbors(self, x, y):
        acc = 0
        for dy in range(y - 1, y + 2):
            for dx in range(x - 1, x + 2):
                if (
                    (dy != y or dx != x) and
                    0 <= dy and dy <= self.height - 1 and
                    0 <= dx and dx <= self.width - 1 and
                    self.cell(dx, dy)
                ):
                    acc += 1
        return acc

    def advance(self):
        ref = copy.deepcopy(self) # ;(
        for y in range(self.height):
            for x in range(self.width):
                neighbors = ref.neighbors(x, y)
                if neighbors == 3:
                    self.set(x, y, True)
                elif neighbors != 2:
                    self.set(x, y, False)
                    
def print_world(world):
    for y in range(world.height):
        for x in range(world.width):
            if world.cell(x, y):
                print("#", end="")
            else:
                print("-", end="")

            if x != world.width - 1:
                print(" ", end="")
        print()

def play(w, h, gens, *set_cells):
    world = World(w, h, set_cells)
    for i in range(gens):
        print("\x1B[2J\x1B[H")
        print_world(world)
        time.sleep(0.25)
        world.advance()

play(10, 10, 32, (1, 0), (2, 1), (2, 2), (1, 2), (0, 2))
