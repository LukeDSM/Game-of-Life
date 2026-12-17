#include <algorithm>
#include <chrono>
#include <initializer_list>
#include <iostream>
#include <thread>
#include <utility>
#include <vector>

struct World {
	int width{};
	int height{};
	std::vector<int> contents;

	World(int w, int h, std::initializer_list<std::pair<int, int>> initialCells = {})
		: width(w), height(h), contents(w * h, 0) {
		for (const auto& [x, y] : initialCells)
			contents[width * y + x] = 1;
	}

	int& cell(int x, int y) { return contents[width * y + x]; }
	int cell(int x, int y) const { return contents[width * y + x]; }
};

void printWorld(const World& world) {
	for (int y{0}; y < world.height; ++y) {
		for (int x{0}; x < world.width; ++x) {
			if (world.cell(x, y))
				std::cout << '#';
			else
				std::cout << '-';

			if (x != world.width - 1)
				std::cout << ' ';
		}

		std::cout << '\n';
	}
}

int getNeighbors(const World& world, int x, int y) {
	int acc{ 0 };

	for (int dy{ y - 1 }; dy <= y + 1; ++dy) {
		for (int dx{ x - 1 }; dx <= x + 1; ++dx) {
			if (
				(dy != y || dx != x)
				&& 0 <= dy && dy < world.height
				&& 0 <= dx && dx < world.width
				&& world.cell(dx, dy)
			)
				acc += 1;
		}
	}

	return acc;
}

void advance(World& world) {
	const World ref{ world }; // ;(

	for (int y{ 0 }; y < world.height; ++y) {
		for (int x{ 0 }; x < world.width; ++x) {
			int nb{ getNeighbors(ref, x, y) };

			if (nb == 3)
				world.cell(x, y) = 1;
			else if (nb == 2)
				world.cell(x, y) = ref.cell(x, y);
			else
				world.cell(x, y) = 0;
		}
	}
}

void play(int w, int h, int gens, std::initializer_list<std::pair<int, int>> initialCells = {}) {
	World world{ w, h, initialCells };

	for (int i{ 0 }; i < gens; ++i) {
		std::cout << "\033[2J\033[1;1H";
		std::cout.flush();
		printWorld(world);
		std::this_thread::sleep_for(std::chrono::duration<double>(0.25));
		advance(world);
	}
}

int main() {
	play(10, 10, 32, { {1, 0}, {2, 1}, {2, 2}, {1, 2}, {0, 2} });

	return 0;
}
