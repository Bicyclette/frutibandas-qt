#pragma once

#include <QAbstractListModel>
#include "board.h"

class BoardModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum BoardRoles {
        posXrole = Qt::UserRole + 1,
        posYRole,
        CellStateRole,
        deleteIndexRole
    };
    BoardModel(const Board& board, QObject* parent = nullptr);
    QHash<int, QByteArray> roleNames() const override;
    int rowCount(const QModelIndex& parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    void notifyUpdate();

private:
    const Board& m_board;
};
