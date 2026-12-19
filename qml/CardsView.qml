import QtQuick

Item {
    id: cardsholder
    width: 996
    height: 510

    property int posX: 27
    property int posY: 181
    property var orangeCards: game.orangeCards
    property var bananaCards: game.bananaCards
    property var myCards: fruitType === "banana" ? bananaCards : orangeCards
    property string fruitType: game.getFruit()

    signal hoveredCard(var cardType)
    signal clickedCard(var cardType)

    Grid {
        id: gridOrange
        width: 190
        height: 510
        x: 0
        y: 0
        columns: 2
        columnSpacing: 10
        rowSpacing: 10

        Repeater {
            model: cardsholder.orangeCards
            delegate: Card {
                width: 90
                height: 120
                type: modelData
                onHoveredCard: function(cardType) {
                    cardsholder.hoveredCard(cardType)
                }
                onClickedCard: function(cardType) {
                    if(game.myTurn) {
                        cardsholder.clickedCard(cardType)
                    }
                }
                hidden: fruitType === "banana"
            }
        }
    }

    Grid {
        id: gridBanana
        width: 190
        height: 510
        x: 806
        y: 0
        columns: 2
        columnSpacing: 10
        rowSpacing: 10

        Repeater {
            model: cardsholder.bananaCards
            delegate: Card {
                width: 90
                height: 120
                type: modelData
                onHoveredCard: function(cardType) {
                    cardsholder.hoveredCard(cardType)
                }
                onClickedCard: function(cardType) {
                    cardsholder.clickedCard(cardType)
                }
                hidden: fruitType === "orange"
            }
        }
    }
}
