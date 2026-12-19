#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QIcon>
#include <QQmlContext>
#include "Game.h"

int main(int argc, char *argv[])
{
    Game game;
    QGuiApplication app(argc, argv);
    QIcon icon(":/qt/qml/frutibandas/assets/icon.png");
    app.setWindowIcon(icon);
    QQmlApplicationEngine engine;
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("frutibandas", "Main");
    engine.rootContext()->setContextProperty("game", &game);

/*
    Board board;
    std::cout << board << '\n';
    board.move(Pawn::Fruit::BANANA, Direction::UP);
    std::cout << board << '\n';
    board.move(Pawn::Fruit::ORANGE, Direction::UP);
    std::cout << board << '\n';
    board.move(Pawn::Fruit::BANANA, Direction::UP);
    std::cout << board << '\n';
    board.move(Pawn::Fruit::ORANGE, Direction::UP);
    std::cout << board << '\n';
    return 0;
*/
    return QGuiApplication::exec();
}
