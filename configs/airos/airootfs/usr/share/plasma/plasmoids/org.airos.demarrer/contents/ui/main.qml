// Menu Démarrer AIR OS : recherche, grille d'applications, nom de l'appareil, redémarrer / éteindre
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.private.sessions as Sessions
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: menu

    readonly property bool sombre: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark
    readonly property color texte: sombre ? "#ffffff" : "#1a1a1a"
    readonly property color gris: sombre ? "#c5c5c5" : "#5a5a5a"
    readonly property color carte: sombre ? "#14ffffff" : "#d9ffffff"
    readonly property color survol: sombre ? "#1fffffff" : "#b3ffffff"
    readonly property color trait: sombre ? "#1affffff" : "#14000000"
    readonly property color accent: sombre ? "#4cc2ff" : "#0067c0"
    property string recherche: ""

    Plasmoid.icon: "air-os"
    preferredRepresentation: compactRepresentation
    hideOnWindowDeactivate: true
    property string appareil: ""
    onExpandedChanged: { if (menu.expanded) { recherche = ""; lireAppareil() } }
    function lireAppareil() { const u = utilisateur.createObject(menu); appareil = u.host; u.destroy() }

    Kicker.RootModel {
        id: racine
        autoPopulate: false
        appletInterface: menu
        appNameFormat: 0
        flat: true
        sorted: true
        showSeparators: false
        showTopLevelItems: true
        showAllApps: true
        showAllAppsCategorized: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: true
        onRefreshed: menu.rafraichir()
        Component.onCompleted: { favoritesModel.initForClient("org.airos.demarrer.favoris"); refresh() }
    }
    Kicker.RunnerModel {
        id: chercheur
        appletInterface: menu
        mergeResults: true
        favoritesModel: racine.favoritesModel
        query: menu.recherche
    }
    Sessions.SessionManagement { id: session }
    Component { id: utilisateur; KCoreAddons.KUser { } }

    property var applis: null
    function rafraichir() { applis = racine.modelForRow(1) }
    readonly property var modeleActif: recherche === "" ? applis : (chercheur.count > 0 ? chercheur.modelForRow(0) : null)

    function ouvrir(i) {
        if (modeleActif && i >= 0 && modeleActif.trigger(i, "", null)) expanded = false
    }

    compactRepresentation: MouseArea {
        id: bouton
        property bool etaitOuvert
        Layout.minimumWidth: 60
        Layout.preferredWidth: 60
        hoverEnabled: true
        onPressed: etaitOuvert = menu.expanded
        onClicked: menu.expanded = !etaitOuvert
        Accessible.name: "Démarrer"
        Accessible.role: Accessible.Button
        Rectangle {
            anchors.centerIn: parent
            width: 56; height: Math.min(40, parent.height - 6); radius: 4
            color: bouton.containsMouse || menu.expanded ? menu.survol : "transparent"
            Image {
                anchors.centerIn: parent
                source: "file:///usr/share/air-os/logo.svg"
                width: 40; height: 17
                sourceSize: Qt.size(160, 68)
                scale: bouton.pressed ? 0.8 : 1
                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            }
        }
    }

    fullRepresentation: FocusScope {
        id: plein
        readonly property real u: Kirigami.Units.gridUnit
        Layout.preferredWidth: Math.min(640, Screen.width - 24)
        Layout.preferredHeight: Math.min(608, Screen.height - 96)
        Layout.minimumWidth: Math.min(320, Screen.width - 24)
        Layout.minimumHeight: 320
        focus: true

        Connections {
            target: menu
            function onExpandedChanged() { if (menu.expanded) { champ.text = ""; champ.forceActiveFocus() } }
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            Rectangle {
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.bottomMargin: 0
                implicitHeight: 40; radius: 4
                color: menu.carte
                border.color: menu.trait
                TextInput {
                    id: champ
                    anchors.fill: parent
                    anchors.leftMargin: 16; anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    focus: true
                    color: menu.texte
                    selectionColor: menu.accent
                    font.pixelSize: 14
                    onTextChanged: menu.recherche = text
                    Keys.onReturnPressed: menu.ouvrir(Math.max(0, grille.currentIndex))
                    Keys.onEnterPressed: menu.ouvrir(Math.max(0, grille.currentIndex))
                    Keys.onDownPressed: { grille.currentIndex = Math.max(0, grille.currentIndex); grille.forceActiveFocus() }
                    Keys.onEscapePressed: menu.expanded = false
                }
                Text {
                    anchors.fill: champ
                    verticalAlignment: Text.AlignVCenter
                    visible: champ.text === ""
                    text: "Rechercher des applications"
                    color: menu.gris
                    font.pixelSize: 14
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 }
                    height: champ.activeFocus ? 2 : 1
                    color: champ.activeFocus ? menu.accent : menu.gris
                }
            }

            Text {
                Layout.topMargin: 20; Layout.bottomMargin: 10; Layout.leftMargin: 28
                text: menu.recherche === "" ? "Applications" : "Résultats"
                color: menu.texte
                font.pixelSize: 14; font.weight: Font.DemiBold
            }

            GridView {
                id: grille
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.leftMargin: 20; Layout.rightMargin: 20
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                cellWidth: Math.floor(width / Math.max(3, Math.floor(width / 96)))
                cellHeight: 88
                model: menu.modeleActif
                currentIndex: menu.recherche === "" ? -1 : 0
                Keys.onReturnPressed: menu.ouvrir(currentIndex)
                Keys.onEnterPressed: menu.ouvrir(currentIndex)
                Keys.onEscapePressed: menu.expanded = false
                Keys.onPressed: event => {
                    if (event.text.trim() !== "") { champ.text += event.text; champ.forceActiveFocus(); event.accepted = true }
                }
                delegate: MouseArea {
                    id: appli
                    required property var model
                    required property int index
                    width: grille.cellWidth; height: grille.cellHeight
                    hoverEnabled: true
                    onClicked: menu.ouvrir(index)
                    Accessible.name: model.display ?? ""
                    Accessible.role: Accessible.Button
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 1; radius: 4
                        color: appli.containsMouse || (appli.GridView.isCurrentItem && (grille.activeFocus || menu.recherche !== "")) ? menu.survol : "transparent"
                    }
                    Kirigami.Icon {
                        id: icone
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 12; width: 32; height: 32
                        source: appli.model.decoration
                    }
                    Text {
                        anchors { top: icone.bottom; topMargin: 6; left: parent.left; right: parent.right; margins: 4 }
                        text: appli.model.display ?? ""
                        color: menu.texte
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight; wrapMode: Text.Wrap; maximumLineCount: 2
                        lineHeight: 0.95
                        font.pixelSize: 12
                    }
                }
                Text {
                    x: 8
                    visible: grille.count === 0
                    text: "Aucune application"
                    color: menu.gris; font.pixelSize: 14
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 60
                color: menu.sombre ? "#0affffff" : "#08000000"
                Rectangle { width: parent.width; height: 1; color: menu.trait }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 28; anchors.rightMargin: 16
                    spacing: 4
                    Text {
                        Layout.fillWidth: true
                        text: menu.appareil
                        elide: Text.ElideRight
                        color: menu.texte; font.pixelSize: 14
                    }
                    Repeater {
                        model: [{ t: "Redémarrer", i: "system-reboot-symbolic", a: "r" }, { t: "Éteindre", i: "system-shutdown-symbolic", a: "e" }]
                        delegate: MouseArea {
                            id: action
                            required property var modelData
                            implicitWidth: rang.implicitWidth + 24; implicitHeight: 40
                            hoverEnabled: true
                            onClicked: { menu.expanded = false; modelData.a === "r" ? session.requestReboot() : session.requestShutdown() }
                            Accessible.name: modelData.t
                            Accessible.role: Accessible.Button
                            Rectangle { anchors.fill: parent; radius: 4; color: action.containsMouse ? menu.survol : "transparent" }
                            Row {
                                id: rang
                                anchors.centerIn: parent
                                spacing: 8
                                Kirigami.Icon { width: 16; height: 16; source: action.modelData.i; color: menu.texte; isMask: true; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: action.modelData.t; color: menu.texte; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
                            }
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: { Plasmoid.activationTogglesExpanded = true; rafraichir(); lireAppareil() }
}
