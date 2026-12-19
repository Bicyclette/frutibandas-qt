pragma Singleton

import QtQuick
import QtWebSockets

QtObject {
    id: network

    readonly property bool connected: socket.status === WebSocket.Open

    property bool authenticated: false
    property string username: ""

    signal createUserResponse(bool success, string message)
    signal loginResponse(bool success, string message)
    signal queueingResponse(bool success)
    signal stopQueueingResponse(bool success)
    signal gameStart(var board,
                     var turn,
                     var fruit,
                     var enemy_username,
                     var card1,
                     var card2,
                     var card3,
                     var ecard1,
                     var ecard2,
                     var ecard3)
    signal moveResponse(var direction)
    signal changeTurn()
    signal receivedCelerite()
    signal receivedCharge()
    signal receivedConfiscation()
    signal receivedConvert(var location)
    signal receivedDesordre()
    signal receivedEnclume(var location)
    signal receivedEntracte()
    signal receivedPetrification(var location)
    signal receivedPiege(var location)
    signal receivedRenforts(var coords)
    signal receivedSolo(var location)
    signal receivedVachette(var column)

    function sendRequest(request) {
        if (!connected) {
            console.log("WebSocket: serveur déconnecté")
            return false
        }

        socket.sendTextMessage(JSON.stringify(request))
        return true
    }

    function registerAccount(username, password) {
        return sendRequest({
                               action: "createUser",
                               username: username,
                               password: password
                           })
    }

    function login(username, password) {
        return sendRequest({
                               action: "login",
                               username: username,
                               password: password
                           })
    }

    function queueing() {
        return sendRequest({
                               action: "queueing"
                           })
    }

    function stopQueueing() {
        return sendRequest({
                               action: "stopQueueing"
                           })
    }

    function move(direction) {
        return sendRequest({
                               action: "move",
                               direction: direction
                           })
    }

    function sendChangeTurn() {
        return sendRequest({
                               action: "changeTurn"
                           })
    }

    function declareWinner(identity) {
        return sendRequest({
                               action: "winner",
                               who: identity
                           })
    }

    function celerite() {
        return sendRequest({
                               action: "celerite"
                           })
    }

    function charge() {
        return sendRequest({
                               action: "charge"
                           })
    }

    function confiscation() {
        return sendRequest({
                               action: "confiscation"
                           })
    }

    function convert(x, y) {
        return sendRequest({
                               action: "convert",
                               location: [x, y]
                           })
    }

    function desordre() {
        return sendRequest({
                               action: "desordre"
                           })
    }

    function enclume(x, y) {
        return sendRequest({
                               action: "enclume",
                               location: [x, y]
                           })
    }

    function entracte() {
        return sendRequest({
                               action: "entracte"
                           })
    }

    function petrify(x, y) {
        return sendRequest({
                               action: "petrify",
                               location: [x, y]
                           })
    }

    function piege(x, y) {
        return sendRequest({
                               action: "piege",
                               location: [x, y]
                           })
    }

    function renforts(coords) {
        return sendRequest({
                               action: "renforts",
                               locations: coords
                           })
    }

    function solo(x, y) {
        return sendRequest({
                               action: "solo",
                               location: [x, y]
                           })
    }

    function vachette(x) {
        return sendRequest({
                               action: "vachette",
                               location: x
                           })
    }

    property WebSocket socket: WebSocket {
        //url: "ws://192.168.1.29:8080"
        url: "ws://localhost:8080"
        active: true

        onStatusChanged: {
            if (status === WebSocket.Open) {
                console.log("WebSocket: connecté")
            }
            else if (status === WebSocket.Closed ||
                     status === WebSocket.Error) {
                network.authenticated = false
                network.username = ""
                console.log("WebSocket: déconnecté")
            }
        }

        onTextMessageReceived: function(message) {
            let response

            try {
                response = JSON.parse(message)
            } catch (error) {
                console.log("Réponse JSON invalide")
                return
            }

            switch (response.action) {
            case "createUserResponse":
                network.createUserResponse(
                            response.success === true,
                            response.message
                            )
                break

            case "loginResponse":
                if (response.success === true) {
                    network.authenticated = true
                }

                network.loginResponse(
                            response.success === true,
                            response.message
                            )
                break

            case "queueingResponse":
                network.queueingResponse(response.success)
                break

            case "stopQueueingResponse":
                network.stopQueueingResponse(response.success)
                break

            case "gameStart":
                network.gameStart(response.board,
                                  response.turn,
                                  response.fruit,
                                  response.enemy_username,
                                  response.card1,
                                  response.card2,
                                  response.card3,
                                  response.ecard1,
                                  response.ecard2,
                                  response.ecard3)
                break

            case "move":
                network.moveResponse(response.direction)
                break

            case "changeTurn":
                network.changeTurn()
                break

            case "celerite":
                network.receivedCelerite()
                break

            case "charge":
                network.receivedCharge()
                break

            case "confiscation":
                network.receivedConfiscation()
                break

            case "convert":
                network.receivedConvert(response.location)
                break

            case "desordre":
                network.receivedDesordre()
                break

            case "enclume":
                network.receivedEnclume(response.location)
                break

            case "entracte":
                network.receivedEntracte()
                break

            case "petrify":
                network.receivedPetrification(response.location)
                break

            case "piege":
                network.receivedPiege(response.location)
                break

            case "renforts":
                network.receivedRenforts(response.locations)
                break

            case "solo":
                network.receivedSolo(response.location)
                break

            case "vachette":
                network.receivedVachette(response.location)
                break

            default:
                console.log("Action inconnue :", response.action)
            }
        }
    }
}