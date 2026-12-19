#pragma once

#include "BoardModel.h"
#include "PawnModel.h"
#include <QString>
#include <QList>

class Game : public QObject {
    Q_OBJECT
    Q_PROPERTY(BoardModel* boardModel READ boardModel CONSTANT)
    Q_PROPERTY(PawnModel* pawnModel READ pawnModel CONSTANT)
    Q_PROPERTY(bool myTurn READ myTurn WRITE setMyTurn NOTIFY myTurnChanged)
    Q_PROPERTY(QString username READ username WRITE setUsername)
    Q_PROPERTY(QString enemyUsername READ enemyUsername WRITE setEnemyUsername)
    Q_PROPERTY(int bananaCount READ getBananaCount NOTIFY bananaCountChanged)
    Q_PROPERTY(int orangeCount READ getOrangeCount NOTIFY orangeCountChanged)
    Q_PROPERTY(int winner READ getWinner NOTIFY winnerChanged)
    Q_PROPERTY(QList<int> orangeCards READ orangeCards NOTIFY orangeCardsChanged)
    Q_PROPERTY(QList<int> bananaCards READ bananaCards NOTIFY bananaCardsChanged)

public:
    Game(QObject* parent = nullptr);
    Q_INVOKABLE bool loadBoard(const QVariantList& board);
    BoardModel* boardModel();
    PawnModel* pawnModel();
    bool myTurn();
    void setMyTurn(bool turn);
    Q_INVOKABLE void setFruit(QString fruit);
    Q_INVOKABLE QString getFruit() const;
    Q_INVOKABLE void move(int direction);
    QString username() const;
    void setUsername(QString name);
    QString enemyUsername() const;
    void setEnemyUsername(QString name);
    int getBananaCount() const;
    int getOrangeCount() const;
    Q_INVOKABLE void updateCounts();
    int getWinner() const;
    Q_INVOKABLE void reset();
    QList<int> orangeCards() const;
    QList<int> bananaCards() const;
    Q_INVOKABLE void addCard(int fruitType, int cardType);
    Q_INVOKABLE void removeCard(int fruitType, int cardType);
    Q_INVOKABLE void setTargetCursor();
    Q_INVOKABLE void resetCursor();
    int getFruitDoingCurrentAction();

    Q_INVOKABLE void useCelerite();
    Q_INVOKABLE void useCharge();
    Q_INVOKABLE void useConfiscation();
    Q_INVOKABLE bool useConversion(int x, int y);
    Q_INVOKABLE void useDesordre();
    Q_INVOKABLE bool useEnclume(int x, int y);
    Q_INVOKABLE void useEntracte();
    Q_INVOKABLE bool usePetrification(int x, int y);
    Q_INVOKABLE bool usePiege(int x, int y);
    Q_INVOKABLE QVariantList useRenforts();
    Q_INVOKABLE bool useSolo(int x, int y);
    Q_INVOKABLE void useVachette(int column);

signals:
    void myTurnChanged();
    void bananaCountChanged();
    void orangeCountChanged();
    void winnerChanged();
    void bananaCardsChanged();
    void orangeCardsChanged();

private:
    Board m_board;
    BoardModel m_boardModel;
    PawnModel m_pawnModel;
    bool m_myTurn;
    Pawn::Fruit m_fruit;
    QString m_username;
    QString m_enemyUsername;
    QList<int> m_orangeCards;
    QList<int> m_bananaCards;
    int m_winner;

    bool m_targetCursorActive = false;
};
