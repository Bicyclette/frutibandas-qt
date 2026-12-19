#include "BoardModel.h"

BoardModel::BoardModel(const Board &board, QObject *parent) :
    QAbstractListModel(parent),
    m_board(board) {}

QHash<int, QByteArray> BoardModel::roleNames() const {
    QHash<int, QByteArray> roles;
    roles.insert(posXrole, "posX");
    roles.insert(posYRole, "posY");
    roles.insert(CellStateRole, "cellState");
    roles.insert(deleteIndexRole, "deleteIndex");
    return roles;
}

int BoardModel::rowCount(const QModelIndex& parent) const {
    if(parent.isValid()) {
        return 0;
    }
    return 64;
}

QVariant BoardModel::data(const QModelIndex &index, int role) const {
    if(!index.isValid() || index.row() < 0 || index.row() >= 64) {
        return {};
    }
    const Cell& cell = m_board.getCell(index.row());
    switch(role) {
    case posXrole:
        return cell.getPosX();
    case posYRole:
        return cell.getPosY();
    case CellStateRole:
        return static_cast<int>(cell.getState());
    case deleteIndexRole:
        return cell.getDeleteIndex();
    default:
        return {};
    }
}

void BoardModel::notifyUpdate() {
    emit dataChanged(index(0, 0), index(63, 0));
}