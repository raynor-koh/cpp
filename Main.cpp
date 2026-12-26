#include <iostream>

struct Entity
{
    static int x, y;

    static void Print()
    {
        std::cout << x << " , " << y << std::endl;
    }
};

// Define the static variables
int Entity::x;
int Entity::y;

int main()
{
    Entity e;
    e.x =2;
    e.y = 3;

    Entity e1;
    // Can refer to them like this instead, i.e. two variables in the Entity namespace
    Entity::x = 5;
    Entity::y = 8;

    e.Print();
    Entity::Print();
    std::cin.get();
}
