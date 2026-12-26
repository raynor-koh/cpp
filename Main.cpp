#include <iostream>

#define LOG(x) std::cout << x << std::endl

class Player
{
    int x, y;
    int speed;

    void Move(int xa, int ya)
    {
        x += xa * speed;
        y += ya * speed;
    }
};

struct Vec2
{
    float x, y

    void Add(const Vec2& other)
    {
        x += other.x;
        y += other.y;
    }
}

int main()
{
    Player player;
    player.x = 5;
    player.Move(0,5);
    std::cin.get();
}
