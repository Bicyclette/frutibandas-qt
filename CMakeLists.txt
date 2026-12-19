cmake_minimum_required(VERSION 3.16)

project(frutibandasQt VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick WebSockets)

qt_standard_project_setup(REQUIRES 6.10)

qt_add_executable(${PROJECT_NAME}
    src/main.cpp
    src/board.cpp
    src/board.h
    src/Game.h
    src/Game.cpp
    src/BoardModel.h
    src/BoardModel.cpp
    src/PawnModel.h
    src/PawnModel.cpp
)

set_source_files_properties(
    qml/Colors.qml
    qml/Fonts.qml
    qml/NetworkManager.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(${PROJECT_NAME}
    URI frutibandas

    QML_FILES
    qml/Main.qml
    qml/MainMenu.qml
    qml/LoginPage.qml
    qml/RegisterPage.qml
    qml/CustomTextField.qml
    qml/Colors.qml
    qml/Fonts.qml
    qml/PlayButton.qml
    qml/Point2D.qml
    qml/NetworkManager.qml
    qml/HomePage.qml
    qml/GamePage.qml
    qml/Cell.qml
    qml/Pawn.qml
    qml/Arrow.qml
    qml/Arrows.qml
    qml/CardsView.qml
    qml/Card.qml
    qml/CardDescription.qml
    js/Maths.js

    RESOURCES
    assets/game_UI/background.png
    assets/game_UI/background_abandonner.png
    assets/game_UI/background_connexion.png
    assets/game_UI/card_slot.png
    assets/game_UI/chat.png
    assets/game_UI/frutibouille_frame.png
    assets/game_UI/input_text.png
    assets/game_UI/popup.png
    assets/game_UI/side_dock.png
    assets/fonts/20_verdana_10pt_st.ttf
    assets/fonts/39_verdana.ttf
    assets/fonts/56_Verdana.ttf
    assets/fonts/MatchaWorld.ttf
    assets/game_UI/create_acc_background.png
    assets/game_UI/rays.png
    assets/game_UI/search_opponent.png
    assets/fonts/ChelaOne-Regular.ttf
    assets/game_UI/server_valid_response.png
    assets/game_UI/server_invalid_response.png
    assets/game_UI/board.png
    assets/game_UI/fruits.png
    assets/game_UI/titre.png
    assets/game_UI/create_account.png
    assets/game_UI/background_home.png
    assets/sounds/intro.wav
    assets/sounds/loop.wav
    assets/sounds/loop_home.wav
    assets/sounds/intro_home.wav
    assets/game_UI/bouton_play_hover.png
    assets/game_UI/bouton_play.png
    assets/cards/celerite.png
    assets/cards/charge.png
    assets/cards/confiscation.png
    assets/cards/conversion.png
    assets/cards/desordre.png
    assets/cards/enclume.png
    assets/cards/entracte.png
    assets/cards/petrification.png
    assets/cards/piege.png
    assets/cards/renforts.png
    assets/cards/solo.png
    assets/cards/vachette.png
    assets/cards/verso.png
    assets/icon.png
    assets/game_UI/arrow.png
    assets/board/armed.png
    assets/board/board.png
    assets/board/dying.png
    assets/pawns/banana/green/dying.png
    assets/pawns/banana/green/flying_left.png
    assets/pawns/banana/green/flying_right.png
    assets/pawns/banana/green/move_bottom.png
    assets/pawns/banana/green/move_left.png
    assets/pawns/banana/green/move_right.png
    assets/pawns/banana/green/move_top.png
    assets/pawns/banana/green/pawn.png
    assets/pawns/banana/green/petrification.png
    assets/pawns/banana/green/pushed_bottom.png
    assets/pawns/banana/green/pushed_left.png
    assets/pawns/banana/green/pushed_right.png
    assets/pawns/banana/green/pushed_top.png
    assets/pawns/banana/red/dying.png
    assets/pawns/banana/red/flying_left.png
    assets/pawns/banana/red/flying_right.png
    assets/pawns/banana/red/move_bottom.png
    assets/pawns/banana/red/move_left.png
    assets/pawns/banana/red/move_right.png
    assets/pawns/banana/red/move_top.png
    assets/pawns/banana/red/pawn.png
    assets/pawns/banana/red/petrification.png
    assets/pawns/banana/red/pushed_bottom.png
    assets/pawns/banana/red/pushed_left.png
    assets/pawns/banana/red/pushed_right.png
    assets/pawns/banana/red/pushed_top.png
    assets/pawns/orange/green/dying.png
    assets/pawns/orange/green/flying_left.png
    assets/pawns/orange/green/flying_right.png
    assets/pawns/orange/green/move_bottom.png
    assets/pawns/orange/green/move_left.png
    assets/pawns/orange/green/move_right.png
    assets/pawns/orange/green/move_top.png
    assets/pawns/orange/green/pawn.png
    assets/pawns/orange/green/petrification.png
    assets/pawns/orange/green/pushed_bottom.png
    assets/pawns/orange/green/pushed_left.png
    assets/pawns/orange/green/pushed_right.png
    assets/pawns/orange/green/pushed_top.png
    assets/pawns/orange/red/dying.png
    assets/pawns/orange/red/flying_left.png
    assets/pawns/orange/red/flying_right.png
    assets/pawns/orange/red/move_bottom.png
    assets/pawns/orange/red/move_left.png
    assets/pawns/orange/red/move_right.png
    assets/pawns/orange/red/move_top.png
    assets/pawns/orange/red/pawn.png
    assets/pawns/orange/red/petrification.png
    assets/pawns/orange/red/pushed_bottom.png
    assets/pawns/orange/red/pushed_left.png
    assets/pawns/orange/red/pushed_right.png
    assets/pawns/orange/red/pushed_top.png
    assets/game_UI/arrow_hover.png
    assets/game_UI/banana_loose.png
    assets/game_UI/banana_win.png
    assets/game_UI/orange_win.png
    assets/game_UI/orange_loose.png
    assets/game_UI/viseur.png
)

set_target_properties(${PROJECT_NAME} PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING
    ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(${PROJECT_NAME}
    PRIVATE Qt6::Quick
)

install(TARGETS ${PROJECT_NAME}
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
