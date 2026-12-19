#ifndef BOARD_H
#define BOARD_H

#include <array>
#include <iostream>
#include <vector>

namespace DebugTextColor{
inline constexpr const char * RED("\033[31m");
inline constexpr const char * ORANGE = "\033[38;2;255;140;0m";
inline constexpr const char * YELLOW("\033[33m");
inline constexpr const char * GREEN("\033[32m");
inline constexpr const char * BLACK("\033[30m");
inline constexpr const char * WHITE("\033[37m");
inline constexpr const char * RESET("\033[0m");
}

class Cell;

enum class Direction {
    UP,
    DOWN,
    RIGHT,
    LEFT
};

Direction getOppositeDirection(const Direction d);

/**
 * @class Pawn
 * @brief A pawn standing on a board's cell.
 */
class Pawn {
public:
    enum class Fruit {
        BANANA,
        ORANGE
    };

    enum class State {
        ALIVE,
        DEAD,
        PETRIFIED
    };

public:
    Pawn();
    Pawn(Pawn::Fruit fruit, Pawn::State state);
    Pawn::Fruit getFruit() const;
    Pawn::State getState() const;
    void setState(Pawn::State state);
    void setFruit(Pawn::Fruit fruit);
    Cell* getCell() const;
    void setCell(Cell* cell);
    bool isConverted() const;
    void setConverted(bool value);
    void convert();
    void kill(int x, int y);
    int getDeathX() const;
    void setDeathX(int value);
    int getDeathY() const;
    void setDeathY(int value);
    int getWaveIndex() const;
    void setWaveIndex(int index);
    bool isPushed() const;
    void setIsPushed(bool pushed);

private:
    Pawn::Fruit m_fruit;
    Pawn::State m_state;
    Cell * m_cell;
    bool m_converted;
    int m_deathX;
    int m_deathY;
    int m_waveIndex;
    bool m_isPushed;
};

/**
 * @class Cell
 * @brief A single cell of the board.
 */

class Cell {
public:
    enum class State {
        ALIVE,
        DESTROYED,
        ARMED,
        ARMED_HIDDEN
    };

public:
    Cell();
    Cell(int posX, int posY);
    Cell::State getState() const;
    void setState(Cell::State state);
    int getPosX() const;
    int getPosY() const;
    void setPos(int posX, int posY);
    Pawn* getPawn();
    const Pawn *getPawn() const;
    void setPawn(Pawn* pawn);
    int getDeleteIndex() const;
    void setDeleteIndex(int index);

private:
    int m_posX;
    int m_posY;
    Cell::State m_state;
    Pawn * m_pawn;
    int m_deleteIndex;
};

/**
 * @class Board
 * @brief An 8*8 board containing 64 cells.
 */

class Board {
private:
    struct Move {
        Pawn * m_pawn{nullptr};
        Cell * m_from{nullptr};
        Cell * m_to{nullptr};
        bool pawnWillDie{false};
    };

    struct BorderIndex {
        int m_left{0};
        int m_right{7};
        int m_top{0};
        int m_bottom{7};
    };

    enum class Border {
        TOP,
        LEFT,
        BOTTOM,
        RIGHT
    };

public:
    Board();
    Board(const Board&) = delete;
    Board& operator=(const Board&) = delete;
    Board(Board&&) = delete;
    Board& operator=(Board&&) = delete;
    const Cell& getCell(int index) const;
    Cell& getCell(int index);
    Pawn& getPawn(const Pawn::Fruit type, const int index);
    const Pawn& getPawn(const Pawn::Fruit type, const int index) const;
    int bananaCount() const;
    int orangeCount() const;
    void move(const Pawn::Fruit fruit, const Direction d);
    void reset();
    bool throwAnvil(int posX, int posY);
    bool releaseTheCow(int column);
    bool petrify(int posX, int posY);
    bool convert(int posX, int posY);
    bool trap(int posX, int posY);
    bool solo(int posX, int posY);

private:
    void init();
    Cell* getAdjacentCell(const Cell & cell, const Direction d);
    bool pathIsBlocked(const Direction d, const int sourceX, const int sourceY);
    void computeMove(const Pawn::Fruit fruit, const Direction direction);
    void applyMove(const Direction d);
    bool pawnIsPushed(const Pawn * pawn, const Pawn::Fruit pusher, const Direction d);
    void deleteEmptyBorders();
    bool hasValidBorders() const;
    bool isBorderEmpty(Border border) const;
    void deleteBorder(Border border);
    int computeWaveIndex(Pawn* pawn, const Direction direction);
    friend std::ostream& operator<<(std::ostream& out, const Board & board);

private:
    std::array<Cell, 64> m_cells;
    std::array<Pawn, 32> m_bananas;
    std::array<Pawn, 32> m_oranges;
    std::vector<Move> m_moves;
    BorderIndex m_borders;
    int m_cellDeleteIndex{0};
};

enum class Card {
    CELERITE, // 0
    CHARGE, // 1
    CONFISCATION, // 2
    CONVERSION, // 3
    DESORDRE, // 4
    ENCLUME, // 5
    ENTRACTE, // 6
    PETRIFICATION, // 7
    PIEGE, // 8
    RENFORTS, // 9
    SOLO, // 10
    VACHETTE // 11
};

#endif // BOARD_H
