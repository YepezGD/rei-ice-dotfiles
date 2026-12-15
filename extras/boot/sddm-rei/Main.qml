// REI ICE // MAGI SYSTEM — pantalla de inicio de sesion para SDDM.
// Tema autocontenido: solo usa QtQuick y la API de SDDM (sddm, userModel,
// sessionModel, config). No requiere Plasma/Kirigami.

import QtQuick 2.15
import QtQuick.Controls 2.15

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0b1118"

    FontLoader { id: rajdhani; source: "Rajdhani-Regular.ttf" }
    FontLoader { id: rajdhaniBold; source: "Rajdhani-Bold.ttf" }

    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#0b1118"
        opacity: 0.55
    }

    // Marco HUD
    Rectangle {
        anchors.fill: parent
        anchors.margins: 26
        color: "transparent"
        border.color: "#2f82b4"
        border.width: 1
    }

    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 26
        width: 64
        height: 3
        color: "#e23a4e"
    }

    Column {
        id: panel
        anchors.centerIn: parent
        width: 420
        spacing: 16

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "REI // ICE"
            color: "#e8f2fa"
            font.family: rajdhaniBold.name
            font.pixelSize: 48
            font.letterSpacing: 6
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "MAGI SYSTEM // LOGIN"
            color: "#5aaee0"
            font.family: "JetBrains Mono"
            font.pixelSize: 13
            font.letterSpacing: 3
        }

        Item { width: 1; height: 10 }

        Rectangle {
            width: parent.width
            height: 48
            color: "#12202d"
            border.color: userField.activeFocus ? "#5aaee0" : "#2f4a5e"
            border.width: 1
            radius: 2

            TextField {
                id: userField
                anchors.fill: parent
                anchors.margins: 1
                placeholderText: "USUARIO"
                color: "#e8f2fa"
                placeholderTextColor: "#6f8ba0"
                font.family: rajdhani.name
                font.pixelSize: 17
                selectByMouse: true
                background: Rectangle { color: "transparent" }
                onAccepted: passField.forceActiveFocus()
                Component.onCompleted: text = userModel.lastUser || ""
            }
        }

        Rectangle {
            width: parent.width
            height: 48
            color: "#12202d"
            border.color: passField.activeFocus ? "#5aaee0" : "#2f4a5e"
            border.width: 1
            radius: 2

            TextField {
                id: passField
                anchors.fill: parent
                anchors.margins: 1
                placeholderText: "CONTRASENA"
                echoMode: TextInput.Password
                color: "#e8f2fa"
                placeholderTextColor: "#6f8ba0"
                font.family: rajdhani.name
                font.pixelSize: 17
                selectByMouse: true
                background: Rectangle { color: "transparent" }
                onAccepted: root.doLogin()
            }
        }

        Button {
            id: loginButton
            width: parent.width
            height: 50
            text: "ENTRAR"
            onClicked: root.doLogin()

            background: Rectangle {
                color: loginButton.down ? "#2f82b4" : "#5aaee0"
                radius: 2
            }
            contentItem: Text {
                text: loginButton.text
                color: "#0b1118"
                font.family: rajdhaniBold.name
                font.pixelSize: 19
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Text {
            id: message
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            color: "#e23a4e"
            font.family: "JetBrains Mono"
            font.pixelSize: 12
            text: ""
            wrapMode: Text.WordWrap
        }

        ComboBox {
            id: sessionBox
            width: parent.width
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 22

            Text {
                text: "APAGAR"
                visible: sddm.canPowerOff
                color: powerArea.containsMouse ? "#5aaee0" : "#7fa8c4"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                font.letterSpacing: 2
                MouseArea {
                    id: powerArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }

            Text {
                text: "REINICIAR"
                visible: sddm.canReboot
                color: rebootArea.containsMouse ? "#5aaee0" : "#7fa8c4"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                font.letterSpacing: 2
                MouseArea {
                    id: rebootArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }

            Text {
                text: "SUSPENDER"
                visible: sddm.canSuspend
                color: suspendArea.containsMouse ? "#5aaee0" : "#7fa8c4"
                font.family: "JetBrains Mono"
                font.pixelSize: 11
                font.letterSpacing: 2
                MouseArea {
                    id: suspendArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.suspend()
                }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "PATTERN BLUE / SYNC 00.0"
            color: "#5d7f99"
            font.family: "JetBrains Mono"
            font.pixelSize: 10
            font.letterSpacing: 2
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            message.text = "ACCESO DENEGADO"
            passField.text = ""
            passField.forceActiveFocus()
        }
        function onLoginSucceeded() {
            message.text = ""
        }
    }

    function doLogin() {
        if (userField.text.length === 0) {
            message.text = "USUARIO REQUERIDO"
            userField.forceActiveFocus()
            return
        }
        message.text = ""
        sddm.login(userField.text, passField.text, sessionBox.currentIndex)
    }

    Component.onCompleted: {
        if (userField.text.length > 0)
            passField.forceActiveFocus()
        else
            userField.forceActiveFocus()
    }
}
