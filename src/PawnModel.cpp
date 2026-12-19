#include "PawnModel.h"

PawnModel::PawnModel(const Board& board, QObject* parent) :
    QAbstractListModel(parent),
    m_board(board)
{}

QHash<int, QByteArray> PawnModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles.insert(PawnRoles::posXRole, "posX");
    roles.insert(PawnRoles::posYRole, "posY");
    roles.insert(PawnRoles::FruitRole, "fruit");
    roles.insert(PawnRoles::PawnStateRole, "pawnState");
    roles.insert(PawnRoles::convertedRole, "converted");
    roles.insert(PawnRoles::waveIndexRole, "waveIndex");
    roles.insert(PawnRoles::isPushedRole, "isPushed");
    return roles;
}

int PawnModel::rowCount(const QModelIndex &parent) const {
    if(parent.isValid()) {
        return 0;
    }
    return 64;
}

QVariant PawnModel::data(const QModelIndex& index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= 64) {
        return {};
    }
    const int row = index.row();
    const Pawn& pawn = row < 32 ? m_board.getPawn(Pawn::Fruit::BANANA, row) : m_board.getPawn(Pawn::Fruit::ORANGE, row - 32);
    const Cell* cell = pawn.getCell();
    switch (role) {
    case posXRole:
        return cell ? cell->getPosX() : pawn.getDeathX();
    case posYRole:
        return cell ? cell->getPosY() : pawn.getDeathY();
    case FruitRole:
        return static_cast<int>(pawn.getFruit());
    case PawnStateRole:
        return static_cast<int>(pawn.getState());
    case convertedRole:
        return pawn.isConverted();
    case waveIndexRole:
        return pawn.getWaveIndex();
    case isPushedRole:
        return pawn.isPushed();
    default:
        return {};
    }
}


void PawnModel::notifyUpdate() {
    emit dataChanged(index(0, 0), index(63, 0));
}