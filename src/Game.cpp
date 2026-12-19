#include "Game.h"
#include <QPixmap>
#include <QCursor>
#include <QGuiApplication>
#include <QDirIterator>
#include <QDebug>

Game::Game(QObject* parent) :
    QObject(parent),
    m_boardModel(m_board, this),
    m_pawnModel(m_board, this),
    m_myTurn(true),
    m_fruit(Pawn::Fruit::BANANA),
    m_username(""),
    m_enemyUsername(""),
    m_winner(-1)
{}

BoardModel* Game::boardModel() {
    return &m_boardModel;
}

PawnModel* Game::pawnModel() {
    return &m_pawnModel;
}

bool Game::myTurn() {
    return m_myTurn;
}

void Game::setMyTurn(bool turn) {
    m_myTurn = turn;
    emit myTurnChanged();
}

void Game::setFruit(QString fruit) {
    m_fruit = fruit == "banana" ? Pawn::Fruit::BANANA : Pawn::Fruit::ORANGE;
}

QString Game::getFruit() const {
    return m_fruit == Pawn::Fruit::BANANA ? "banana" : "orange";
}

void Game::move(int direction) {
    Pawn::Fruit enemyFruit = (m_fruit == Pawn::Fruit::BANANA) ? Pawn::Fruit::ORANGE : Pawn::Fruit::BANANA;
    Pawn::Fruit fruit = m_myTurn ? m_fruit : enemyFruit;

    if(direction == 0) {
        m_board.move(fruit, Direction::UP);
    } else if(direction == 1) {
        m_board.move(fruit, Direction::DOWN);
    } else if(direction == 2) {
        m_board.move(fruit, Direction::RIGHT);
    } else {
        m_board.move(fruit, Direction::LEFT);
    }
    m_boardModel.notifyUpdate();
    m_pawnModel.notifyUpdate();

    // check if there is a winner
    if(m_board.bananaCount() == 0) {
        m_winner = static_cast<int>(Pawn::Fruit::ORANGE);
    } else if(m_board.orangeCount() == 0) {
        m_winner = static_cast<int>(Pawn::Fruit::BANANA);
    }
}

QString Game::username() const {
    return m_username;
}

void Game::setUsername(QString name) {
    m_username = name;
}

QString Game::enemyUsername() const {
    return m_enemyUsername;
}

void Game::setEnemyUsername(QString name) {
    m_enemyUsername = name;
}

int Game::getBananaCount() const {
    return m_board.bananaCount();
}

int Game::getOrangeCount() const {
    return m_board.orangeCount();
}

void Game::updateCounts() {
    emit bananaCountChanged();
    emit orangeCountChanged();
    emit winnerChanged();
}

int Game::getWinner() const {
    return m_winner;
}

void Game::reset() {
    m_board.reset();
    m_winner = -1;
    m_myTurn = false;
    m_enemyUsername.clear();
    m_orangeCards.clear();
    m_bananaCards.clear();
    m_targetCursorActive = false;
}

QList<int> Game::orangeCards() const {
    return m_orangeCards;
}

QList<int> Game::bananaCards() const {
    return m_bananaCards;
}

void Game::addCard(int fruitType, int cardType) {
    if(fruitType == 0) {
        m_bananaCards.append(cardType);
        emit bananaCardsChanged();
    } else {
        m_orangeCards.append(cardType);
        emit orangeCardsChanged();
    }
}

void Game::removeCard(int fruitType, int cardType) {
    if(fruitType == 0) {
        m_bananaCards.removeOne(cardType);
        emit bananaCardsChanged();
    } else {
        m_orangeCards.removeOne(cardType);
        emit orangeCardsChanged();
    }
}

bool Game::loadBoard(const QVariantList& board) {
    int index = 0;
    int bananaIndex = -1;
    int orangeIndex = -1;
    for(const QVariant& entry : board) {
        const QVariantMap& cell = entry.toMap();
        QString fruit = cell.value("fruit").toString();

        Pawn::Fruit fruitType = (fruit == "b") ? Pawn::Fruit::BANANA : Pawn::Fruit::ORANGE;
        if(fruitType == Pawn::Fruit::BANANA) { bananaIndex++; }
        else { orangeIndex++; }
        if(bananaIndex >= 32 || orangeIndex >= 32) { return false; }

        int x = cell.value("x").toInt();
        int y = cell.value("y").toInt();
        if(x < 0 || x >= 8 || y < 0 || y >= 8) { return false; }

        Pawn& p = m_board.getPawn(fruitType, (fruitType == Pawn::Fruit::BANANA) ? bananaIndex : orangeIndex);
        Cell& c = m_board.getCell(index);
        c.setPos(x, y);
        c.setPawn(&p);
        c.setState(Cell::State::ALIVE);
        p.setFruit(fruitType);
        p.setCell(&c);
        p.setState(Pawn::State::ALIVE);

        index++;
    }

    return true;
}

void Game::setTargetCursor() {
    if (m_targetCursorActive)
        return;
    QPixmap pixmap(":/qt/qml/frutibandas/assets/game_UI/viseur.png");
    if (pixmap.isNull())
        return;
    QGuiApplication::setOverrideCursor(QCursor(pixmap));
    m_targetCursorActive = true;
}

void Game::resetCursor() {
    if (!m_targetCursorActive)
        return;

    QGuiApplication::restoreOverrideCursor();
    m_targetCursorActive = false;
}

int Game::getFruitDoingCurrentAction() {
    Pawn::Fruit enemyFruit = (m_fruit == Pawn::Fruit::BANANA) ? Pawn::Fruit::ORANGE : Pawn::Fruit::BANANA;
    int fruitType = static_cast<int>(m_myTurn ? m_fruit : enemyFruit);
    return fruitType;
}

void Game::useCelerite() {
    int fruitType = getFruitDoingCurrentAction();
    int cardType = static_cast<int>(Card::CELERITE);
    removeCard(fruitType, cardType);
}

void Game::useCharge() {
    int fruitType = getFruitDoingCurrentAction();
    int cardType = static_cast<int>(Card::CHARGE);
    removeCard(fruitType, cardType);
}

void Game::useConfiscation() {

}

bool Game::useConversion(int x, int y) {
    return true;
}

void Game::useDesordre() {

}

bool Game::useEnclume(int x, int y) {
    return true;
}

void Game::useEntracte() {

}

bool Game::usePetrification(int x, int y) {
    int fruitType = getFruitDoingCurrentAction();
    int cardType = static_cast<int>(Card::PETRIFICATION);
    if (!m_board.petrify(x, y)) {
        return false;
    }
    removeCard(fruitType, cardType);
    m_pawnModel.notifyUpdate();
    return true;
}

bool Game::usePiege(int x, int y) {
    return true;
}

QVariantList Game::useRenforts() {
    return QVariantList();
}

bool Game::useSolo(int x, int y) {
    return true;
}

void Game::useVachette(int column) {

}
