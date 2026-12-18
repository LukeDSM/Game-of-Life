using System;
using System.Threading;

class World {
    private readonly bool[,] _contents;
    public int Width { get; }
    public int Height { get; }

    public World(int w, int h, params (int X, int Y)[] initialCells) {
        Width = w;
        Height = h;
        _contents = new bool[h, w];

        foreach (var (x, y) in initialCells) {
            _contents[y, x] = true;
        }
    }

    public void Print() {
        for (int y = 0; y < Height; y++) {
            for (int x = 0; x < Width; x++) {
                Console.Write(_contents[y, x] ? '#' : '-');

                if (x != Width - 1)
                    Console.Write(' ');
            }

            Console.WriteLine();
        }
    }

    private int CountNeighbors(int x, int y, bool[,] world) {
        int acc = 0;

        for (int dy = y - 1; dy <= y + 1; dy++) {
            for (int dx = x - 1; dx <= x + 1; dx++) {
                if ((dy != y || dx != x)
                    && 0 <= dy && dy < Height
                    && 0 <= dx && dx < Width
                    && world[dy, dx]) {

                    acc += 1;
                }
            }
        }

        return acc;
    }

    public void Advance() {
        var reference = (bool[,])_contents.Clone();

        for (int y = 0; y < Height; y++) {
            for (int x = 0; x < Width; x++) {
                int nb = CountNeighbors(x, y, reference);

                if (nb == 3)
                    _contents[y, x] = true;
                else if (nb != 2)
                    _contents[y, x] = false;
            }
        }
    }
}

class Program {
    static void Main(string[] args) {
        Play(10, 10, 32, (1, 0), (2, 1), (2, 2), (1, 2), (0, 2));
    }

    private static void Play(int w, int h, int gens, params (int X, int Y)[] initialCells) {
        var world = new World(w, h, initialCells);

        for (int i = 0; i < gens; i++) {
            Console.Clear();
            world.Print();
            Thread.Sleep(250);
            world.Advance();
        }
    }
}
