#pragma once

#include <QAbstractListModel>
#include "board.h"

class PawnModel : public QAbstractListModel {
    Q_OBJECT
public:
    enum PawnRoles {
        posXRole = Qt::UserRole + 1,
        posYRole,
        FruitRole,
        PawnStateRole,
        convertedRole,
        waveIndexRole,
        isPushedRole
    };
    PawnModel(const Board& board, QObject* parent = nullptr);
    QHash<int, QByteArray> roleNames() const override;
    int rowCount(const QModelIndex &parent = QModelIndex()) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    void notifyUpdate();
private:
    const Board& m_board;
};
