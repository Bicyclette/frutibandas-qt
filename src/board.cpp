#include "board.h"
#include <vector>
#include <numeric>
#include <random>

Direction getOppositeDirection(const Direction d) {
    if(d == Direction::UP) {
        return Direction::DOWN;
    } else if(d == Direction::DOWN) {
        return Direction::UP;
    } else if(d == Direction::RIGHT) {
        return Direction::LEFT;
    } else {
        return Direction::RIGHT;
    }
}

Pawn::Pawn() :
    m_fruit(Pawn::Fruit::BANANA),
    m_state(Pawn::State::ALIVE),
    m_cell(nullptr),
    m_converted(false),
    m_deathX(-1),
    m_deathY(-1),
    m_waveIndex(0),
    m_isPushed(false)
{}

Pawn::Pawn(Pawn::Fruit fruit, Pawn::State state) :
    m_fruit(fruit),
    m_state(state),
    m_cell(nullptr),
    m_converted(false),
    m_deathX(-1),
    m_deathY(-1),
    m_waveIndex(0),
    m_isPushed(false)
{}

Pawn::Fruit Pawn::getFruit() const {
    return m_fruit;
}

Pawn::State Pawn::getState() const {
    return m_state;
}

void Pawn::setState(Pawn::State state) {
    m_state = state;
}

void Pawn::setFruit(Pawn::Fruit fruit) {
    m_fruit = fruit;
}

Cell* Pawn::getCell() const {
    return m_cell;
}

void Pawn::setCell(Cell* cell) {
    m_cell = cell;
}

bool Pawn::isConverted() const {
    return m_converted;
}

void Pawn::setConverted(bool value) {
    m_converted = value;
}

void Pawn::convert() {
    m_converted = true;
}

void Pawn::kill(int x, int y) {
    m_deathX = x;
    m_deathY = y;
    m_state = State::DEAD;
    m_cell = nullptr;
}

int Pawn::getDeathX() const {
    return m_deathX;
}

void Pawn::setDeathX(int value) {
    m_deathX = value;
}

int Pawn::getDeathY() const {
    return m_deathY;
}

void Pawn::setDeathY(int value) {
    m_deathY = value;
}

int Pawn::getWaveIndex() const {
    return m_waveIndex;
}

void Pawn::setWaveIndex(int index) {
    m_waveIndex = index;
}

bool Pawn::isPushed() const {
    return m_isPushed;
}

void Pawn::setIsPushed(bool pushed) {
    m_isPushed = pushed;
}

Cell::Cell() :
    m_posX(-1),
    m_posY(-1),
    m_state(Cell::State::ALIVE),
    m_pawn(nullptr)
{}

Cell::Cell(int posX, int posY) :
    m_posX(posX),
    m_posY(posY),
    m_state(Cell::State::ALIVE),
    m_pawn(nullptr)
{}

Cell::State Cell::getState() const {
    return m_state;
}

void Cell::setState(Cell::State state) {
    m_state = state;
}

int Cell::getPosX() const {
    return m_posX;
}

int Cell::getPosY() const {
    return m_posY;
}

void Cell::setPos(int posX, int posY) {
    m_posX = posX;
    m_posY = posY;
}

Pawn* Cell::getPawn() {
    return m_pawn;
}

const Pawn* Cell::getPawn() const {
    return m_pawn;
}

void Cell::setPawn(Pawn* pawn) {
    m_pawn = pawn;
}

int Cell::getDeleteIndex() const {
    return m_deleteIndex;
}

void Cell::setDeleteIndex(int index) {
    m_deleteIndex = index;
}

Board::Board() {
    m_moves.reserve(64);
    //init();
}

const Cell& Board::getCell(int index) const
{
    return m_cells[index];
}

Cell& Board::getCell(int index) {
    return m_cells[index];
}

Pawn& Board::getPawn(const Pawn::Fruit type, const int index) {
    if(type == Pawn::Fruit::BANANA) {
        return m_bananas[index];
    }
    return m_oranges[index];
}

const Pawn& Board::getPawn(const Pawn::Fruit type, const int index) const {
    if(type == Pawn::Fruit::BANANA) {
        return m_bananas[index];
    }
    return m_oranges[index];
}

void Board::init() {
    std::vector<int> indices(64);
    std::iota(indices.begin(), indices.end(), 0);

    std::random_device rd;
    std::mt19937 rng(rd());
    for(int i{0}; i < 64; ++i) {
        std::uniform_int_distribution<int> distribution(0, 63-i);
        int rndNumber = distribution(rng);
        int index = indices[rndNumber];
        indices[rndNumber] = indices.back();
        indices.pop_back();

        m_cells[index].setPos(index % 8, index / 8);
        if(i < 32) {
            m_cells[index].setPawn(&m_bananas[i]);
            m_bananas[i].setCell(&m_cells[index]);
        } else {
            m_cells[index].setPawn(&m_oranges[i - 32]);
            m_oranges[i - 32].setCell(&m_cells[index]);
            m_oranges[i - 32].setFruit(Pawn::Fruit::ORANGE);
        }
    }
}

void Board::reset() {
    m_borders.m_top = 0;
    m_borders.m_bottom = 7;
    m_borders.m_left = 0;
    m_borders.m_right = 7;
    m_cellDeleteIndex = 0;
    m_moves.clear();
    for(Cell& cell : m_cells) {
        cell.setState(Cell::State::ALIVE);
        cell.setPawn(nullptr);
        cell.setDeleteIndex(0);
    }
    for(Pawn& pawn : m_bananas) {
        pawn.setState(Pawn::State::ALIVE);
        pawn.setCell(nullptr);
        pawn.setConverted(false);
        pawn.setWaveIndex(0);
        pawn.setDeathX(-1);
        pawn.setDeathY(-1);
        pawn.setIsPushed(false);
        pawn.setFruit(Pawn::Fruit::BANANA);
    }
    for(Pawn& pawn : m_oranges) {
        pawn.setState(Pawn::State::ALIVE);
        pawn.setCell(nullptr);
        pawn.setConverted(false);
        pawn.setWaveIndex(0);
        pawn.setDeathX(-1);
        pawn.setDeathY(-1);
        pawn.setIsPushed(false);
        pawn.setFruit(Pawn::Fruit::ORANGE);
    }
}

bool Board::petrify(int posX, int posY) {
    if(posX >= m_borders.m_left && posX <= m_borders.m_right) {
        if(posY >= m_borders.m_top && posY <= m_borders.m_bottom) {
            const int index = posY * 8 + posX;
            if(m_cells[index].getState() == Cell::State::ALIVE) {
                if(m_cells[index].getPawn() != nullptr) {
                    m_cells[index].getPawn()->setState(Pawn::State::PETRIFIED);
                    return true;
                }
                return false;
            }
            return false;
        }
        return false;
    }
    return false;
}

bool Board::convert(int posX, int posY) {
    if(posX >= m_borders.m_left && posX <= m_borders.m_right) {
        if(posY >= m_borders.m_top && posY <= m_borders.m_bottom) {
            const int index = posY * 8 + posX;
            if(m_cells[index].getState() == Cell::State::ALIVE) {
                if(m_cells[index].getPawn() != nullptr) {
                    m_cells[index].getPawn()->convert();
                    return true;
                }
                return false;
            }
            return false;
        }
        return false;
    }
    return false;
}

std::ostream& operator<<(std::ostream& out, const Board & board) {
    out << "==================\n";
    for(int r{0}; r < 8; ++r) {
        out << '|';
        for(int c{0}; c < 8; ++c) {
            const int index{r*8+c};
            const Cell & cell {board.m_cells[index]};
            if(cell.getState() == Cell::State::ALIVE) {
                if(cell.getPawn() != nullptr) {
                    if(cell.getPawn()->getFruit() == Pawn::Fruit::BANANA) {
                        out << DebugTextColor::YELLOW;
                        out << "B ";
                        out << DebugTextColor::RESET;
                    } else {
                        out << DebugTextColor::ORANGE;
                        out << "O ";
                        out << DebugTextColor::RESET;
                    }
                } else {
                    out << DebugTextColor::GREEN;
                    out << "X ";
                    out << DebugTextColor::RESET;
                }
            } else {
                out << DebugTextColor::BLACK;
                out << "X ";
                out << DebugTextColor::RESET;
            }
        }
        out << "|\n";
    }
    out << "==================\n";
    return out;
}

int Board::bananaCount() const {
    int res{0};
    for(const Cell& cell : m_cells) {
        const Pawn * pawn{cell.getPawn()};
        if(pawn != nullptr && pawn->getFruit() == Pawn::Fruit::BANANA) {
            res++;
        }
    }
    return res;
}

int Board::orangeCount() const {
    int res{0};
    for(const Cell& cell : m_cells) {
        const Pawn * pawn{cell.getPawn()};
        if(pawn != nullptr && pawn->getFruit() == Pawn::Fruit::ORANGE) {
            res++;
        }
    }
    return res;
}

void Board::move(const Pawn::Fruit fruit, const Direction d) {
    // reset data
    for(Move & move : m_moves) {
        move.m_pawn->setIsPushed(false);
        move.m_pawn->setWaveIndex(0);
    }
    m_moves.clear();
    m_cellDeleteIndex = 0;

    // process new states
    computeMove(fruit, d);
    applyMove(d);
    deleteEmptyBorders();
}

Cell* Board::getAdjacentCell(const Cell & cell, const Direction d) {
    int posX = cell.getPosX();
    int posY = cell.getPosY();
    switch(d) {
    case Direction::UP:
        posY--;
        break;
    case Direction::DOWN:
        posY++;
        break;
    case Direction::RIGHT:
        posX++;
        break;
    case Direction::LEFT:
        posX--;
        break;
    default:
        return nullptr;
    }
    if(posX >= 0 && posX <= 7 && posY >= 0 && posY <= 7) {
        return &m_cells[posY * 8 + posX];
    }
    return nullptr;
}

bool Board::pathIsBlocked(const Direction d, const int sourceX, const int sourceY) {
    int deltaX{0};
    int deltaY{0};
    switch(d) {
    case Direction::UP:     deltaY--; break;
    case Direction::DOWN:   deltaY++; break;
    case Direction::RIGHT:  deltaX++; break;
    case Direction::LEFT:   deltaX--; break;
    default: return true;
    }
    for(int x = sourceX + deltaX, y = sourceY + deltaY;
         x >= 0 && x <= 7 && y >= 0 && y <= 7;
         x += deltaX, y += deltaY) {
        const Cell & cell = m_cells[y * 8 + x];
        if(cell.getState() != Cell::State::ALIVE || cell.getPawn() == nullptr) {
            return false;
        } else if(cell.getPawn()->getState() == Pawn::State::PETRIFIED) {
            return true;
        }
    }
    return false;
}

void Board::computeMove(const Pawn::Fruit fruit, const Direction direction) {
    const Direction opposite_direction = getOppositeDirection(direction);
    for(Cell & cell : m_cells) {
        Cell::State state = cell.getState();
        Pawn * pawn = cell.getPawn();
        if(state == Cell::State::ALIVE && pawn != nullptr) {
            int posX = cell.getPosX();
            int posY = cell.getPosY();
            if(!pathIsBlocked(direction, posX, posY) &&
                pawn->getState() != Pawn::State::PETRIFIED &&
                (pawn->getFruit() == fruit || pawnIsPushed(pawn, fruit, opposite_direction))) {
                Cell* adjacentCell = getAdjacentCell(cell, direction);
                bool pawnWillDie = (adjacentCell == nullptr) || (adjacentCell->getState() != Cell::State::ALIVE);
                m_moves.emplace_back(pawn, &cell, adjacentCell, pawnWillDie);
                pawn->setIsPushed(pawn->getFruit() != fruit);
                int waveIndex = computeWaveIndex(pawn, opposite_direction);
                pawn->setWaveIndex(waveIndex);
            }
        }
    }
}

void Board::applyMove(const Direction d) {
    for(const auto & move : m_moves) {
        move.m_from->setPawn(nullptr);
    }
    for(const auto & move : m_moves) {
        Pawn * pawn = move.m_pawn;
        Cell * to = move.m_to;
        if(move.pawnWillDie) {
            if (to != nullptr && (to->getState() == Cell::State::ARMED || to->getState() == Cell::State::ARMED_HIDDEN)) {
                to->setState(Cell::State::DESTROYED);
                pawn->kill(to->getPosX(), to->getPosY());
            } else {
                const int dx = d == Direction::LEFT ? -1 :
                                   d == Direction::RIGHT ? 1 : 0;

                const int dy = d == Direction::UP ? -1 :
                                   d == Direction::DOWN ? 1 : 0;
                pawn->kill(move.m_from->getPosX() + dx, move.m_from->getPosY() + dy);
            }
        } else {
            to->setPawn(pawn);
            pawn->setCell(to);
        }
    }
}

bool Board::pawnIsPushed(const Pawn * pawn, const Pawn::Fruit pusher, const Direction d) {
    const Cell * cell = pawn->getCell();
    const Cell * adjacentCell = getAdjacentCell(*cell, d);
    while(adjacentCell != nullptr && adjacentCell->getState() == Cell::State::ALIVE) {
        const Pawn * adjacentPawn = adjacentCell->getPawn();
        if(adjacentPawn == nullptr) {
            return false;
        } else if(adjacentPawn->getState() == Pawn::State::PETRIFIED) {
            return false;
        } else if(adjacentPawn->getFruit() == pusher) {
            return true;
        }
        cell = adjacentCell;
        adjacentCell = getAdjacentCell(*cell, d);
    }
    return false;
}

void Board::deleteEmptyBorders() {
    while (hasValidBorders()) {
        if (isBorderEmpty(Border::TOP)) {
            deleteBorder(Border::TOP);
        } else if (isBorderEmpty(Border::BOTTOM)) {
            deleteBorder(Border::BOTTOM);
        } else if (isBorderEmpty(Border::RIGHT)) {
            deleteBorder(Border::RIGHT);
        } else if (isBorderEmpty(Border::LEFT)) {
            deleteBorder(Border::LEFT);
        } else {
            break;
        }
    }
}

bool Board::hasValidBorders() const {
    return m_borders.m_left <= m_borders.m_right
           && m_borders.m_top <= m_borders.m_bottom;
}

bool Board::isBorderEmpty(Border border) const {
    const bool horizontal = border == Border::TOP || border == Border::BOTTOM;

    const int from = horizontal ? m_borders.m_left : m_borders.m_top;
    const int to = horizontal ? m_borders.m_right : m_borders.m_bottom;

    const int fixedX = border == Border::LEFT ? m_borders.m_left : m_borders.m_right;
    const int fixedY = border == Border::TOP ? m_borders.m_top : m_borders.m_bottom;

    for (int i = from; i <= to; i++) {
        const int x = horizontal ? i : fixedX;
        const int y = horizontal ? fixedY : i;
        if (m_cells[y * 8 + x].getPawn() != nullptr) {
            return false;
        }
    }
    return true;
}

void Board::deleteBorder(Border border) {
    if(border == Border::TOP) {
        const int r = m_borders.m_top;
        for(int c = m_borders.m_left; c <= m_borders.m_right; c++) {
            int index = r * 8 + c;
            m_cells[index].setState(Cell::State::DESTROYED);
            m_cells[index].setDeleteIndex(m_cellDeleteIndex++);
        }
        m_borders.m_top++;
    } else if(border == Border::LEFT) {
        const int c = m_borders.m_left;
        for(int r = m_borders.m_top; r <= m_borders.m_bottom; r++) {
            int index = r * 8 + c;
            m_cells[index].setState(Cell::State::DESTROYED);
            m_cells[index].setDeleteIndex(m_cellDeleteIndex++);
        }
        m_borders.m_left++;
    } else if(border == Border::BOTTOM) {
        const int r = m_borders.m_bottom;
        for(int c = m_borders.m_left; c <= m_borders.m_right; c++) {
            int index = r * 8 + c;
            m_cells[index].setState(Cell::State::DESTROYED);
            m_cells[index].setDeleteIndex(m_cellDeleteIndex++);
        }
        m_borders.m_bottom--;
    } else { // RIGHT
        const int c = m_borders.m_right;
        for(int r = m_borders.m_top; r <= m_borders.m_bottom; r++) {
            int index = r * 8 + c;
            m_cells[index].setState(Cell::State::DESTROYED);
            m_cells[index].setDeleteIndex(m_cellDeleteIndex++);
        }
        m_borders.m_right--;
    }
}

int Board::computeWaveIndex(Pawn* pawn, const Direction direction) {
    int index{-1};
    Cell * cell = pawn->getCell();
    do {
        index++;
        cell = getAdjacentCell(*cell, direction);
    }while(cell != nullptr);
    return index;
}