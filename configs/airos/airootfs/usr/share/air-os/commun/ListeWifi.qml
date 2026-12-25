// Réseaux Wi-Fi réels : liste, mot de passe, connexion
import QtQuick
import QtQuick.Controls.Basic

Column {
    id: racine
    required property var reseau
    property real taille: 14
    property color texte: "#1a1a1a"
    property color gris: "#5a5a5a"
    property color carte: "#fbfdff"
    property color survol: "#f1f7fc"
    property color trait: "#12000000"
    property color accent: "#0067c0"
    property color surAccent: "#ffffff"
    property color alerte: "#c42b1c"
    property bool interrupteur: false
    property bool francais: true
    property string ouvert: ""
    // la liste ne bouge pas pendant la saisie d'un mot de passe
    property var ssids: []
    function synchro() {
        if (ouvert !== "" && ssids.includes(ouvert)) return
        const n = reseau.etat.reseaux.map(r => r.ssid)
        if (JSON.stringify(n) !== JSON.stringify(ssids)) ssids = n
    }
    function q(fr, en) { return francais ? fr : en }
    onOuvertChanged: synchro()
    Connections { target: racine.reseau; function onChange() { racine.synchro() } }
    spacing: 4
    onVisibleChanged: reseau.surveiller(visible)
    Component.onCompleted: { synchro(); reseau.surveiller(visible) }

    component Texte: Text { color: racine.texte; font.family: "Inter"; font.pixelSize: racine.taille; textFormat: Text.PlainText }
    component Bouton: AbstractButton {
        id: b
        property bool principal: false
        implicitHeight: racine.taille * 2.4; implicitWidth: lib.implicitWidth + racine.taille * 2
        Accessible.name: text
        background: Rectangle { radius: 4; opacity: b.enabled ? 1 : .5; color: b.principal ? racine.accent : b.hovered ? racine.survol : racine.carte; border.color: b.visualFocus ? racine.texte : racine.trait }
        contentItem: Item { Texte { id: lib; anchors.centerIn: parent; text: b.text; color: b.principal ? racine.surAccent : racine.texte } }
    }

    Rectangle {   // câble
        visible: racine.reseau.etat.cable
        width: racine.width; height: racine.taille * 4; radius: 4; color: racine.carte; border.color: racine.trait
        Column {
            x: racine.taille; anchors.verticalCenter: parent.verticalCenter; spacing: 2
            Texte { text: racine.q("Câble (Ethernet)", "Cable (Ethernet)") }
            Texte { text: racine.q("Connecté", "Connected"); color: racine.accent; font.pixelSize: racine.taille * .86 }
        }
    }
    Texte {
        visible: !racine.reseau.etat.carte
        width: racine.width; wrapMode: Text.Wrap; color: racine.gris; topPadding: racine.taille * .6
        text: racine.q("Aucune carte Wi-Fi détectée. Dans une machine virtuelle, c'est normal : la connexion passe par l'ordinateur.", "No Wi-Fi card found. This is normal in a virtual machine: it uses the computer's connection.")
    }
    Rectangle {
        visible: racine.reseau.etat.carte && racine.interrupteur
        width: racine.width; height: racine.taille * 4; radius: 4; color: racine.carte; border.color: racine.trait
        Texte { x: racine.taille; anchors.verticalCenter: parent.verticalCenter; text: "Wi-Fi" }
        Bouton {
            anchors { right: parent.right; rightMargin: racine.taille; verticalCenter: parent.verticalCenter }
            enabled: racine.reseau.occupe === ""
            text: racine.reseau.etat.actif ? "Désactiver" : "Activer"
            onClicked: racine.reseau.activer(!racine.reseau.etat.actif)
        }
    }
    Texte {
        visible: racine.reseau.etat.carte && racine.reseau.etat.actif && racine.reseau.etat.reseaux.length === 0
        color: racine.gris; text: racine.q("Recherche des réseaux Wi-Fi…", "Searching for Wi-Fi networks…"); topPadding: racine.taille * .6
    }

    Repeater {
        model: racine.reseau.etat.carte && racine.reseau.etat.actif ? racine.ssids : []
        delegate: Rectangle {
            id: ligne
            required property string modelData
            readonly property var r: racine.reseau.etat.reseaux.find(e => e.ssid === modelData) ?? ({ ssid: modelData, signal: 0, securise: true, connecte: false, connu: false, entreprise: false })
            readonly property bool deplie: racine.ouvert === modelData
            readonly property bool occupe: racine.reseau.occupe === modelData
            readonly property string erreur: racine.reseau.ssidErreur === modelData ? racine.reseau.erreur : ""
            readonly property bool demande: r.securise && !r.connecte && (!r.connu || erreur !== "")
            width: racine.width; height: col.height; radius: 4; clip: true
            color: deplie || zone.containsMouse ? racine.survol : racine.carte; border.color: zone.activeFocus ? racine.texte : racine.trait
            function valider() { if (!demande || mdp.text.length >= 8) racine.reseau.connecter(modelData, demande ? mdp.text : "", r.connu) }
            Column {
                id: col
                width: parent.width
                Item {
                    width: parent.width; height: racine.taille * 4
                    MouseArea {
                        id: zone
                        anchors.fill: parent; hoverEnabled: true; activeFocusOnTab: true
                        Accessible.name: ligne.modelData; Accessible.role: Accessible.Button
                        function basculer() { racine.ouvert = ligne.deplie ? "" : ligne.modelData; if (ligne.deplie && ligne.demande) mdp.forceActiveFocus() }
                        onClicked: basculer()
                        Keys.onSpacePressed: basculer()
                        Keys.onReturnPressed: basculer()
                    }
                    Row {   // force du signal
                        id: barres
                        x: racine.taille; anchors.verticalCenter: parent.verticalCenter; spacing: 2
                        Repeater {
                            model: 4
                            Rectangle { required property int index; width: racine.taille * .22; height: racine.taille * (.35 + index * .25); radius: 1; anchors.bottom: parent.bottom; color: ligne.r.signal > index * 25 ? racine.texte : racine.trait }
                        }
                    }
                    Column {
                        anchors { left: barres.right; leftMargin: racine.taille; right: parent.right; rightMargin: racine.taille; verticalCenter: parent.verticalCenter }
                        spacing: 2
                        Texte { width: parent.width; elide: Text.ElideRight; text: ligne.modelData }
                        Texte {
                            width: parent.width; elide: Text.ElideRight; font.pixelSize: racine.taille * .86
                            color: ligne.r.connecte ? racine.accent : racine.gris
                            text: ligne.occupe ? racine.q("Connexion…", "Connecting…") : ligne.r.connecte ? racine.q("Connecté", "Connected") : (ligne.r.securise ? racine.q("Sécurisé", "Secured") : racine.q("Ouvert", "Open")) + (ligne.r.connu ? racine.q(", enregistré", ", saved") : "")
                        }
                    }
                }
                Column {
                    visible: ligne.deplie
                    x: racine.taille; width: parent.width - 2 * x; spacing: racine.taille * .6; bottomPadding: racine.taille
                    TextField {
                        id: mdp
                        visible: ligne.demande && !ligne.r.entreprise
                        width: parent.width; height: racine.taille * 2.6
                        font.family: "Inter"; font.pixelSize: racine.taille; color: racine.texte
                        placeholderText: racine.q("Mot de passe du Wi-Fi", "Wi-Fi password"); placeholderTextColor: racine.gris
                        echoMode: voir.checked ? TextInput.Normal : TextInput.Password
                        inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhSensitiveData
                        enabled: !ligne.occupe
                        onAccepted: ligne.valider()
                        background: Rectangle { radius: 4; color: racine.carte; border.color: mdp.activeFocus ? racine.accent : racine.gris }
                    }
                    CheckBox {
                        id: voir
                        visible: mdp.visible; padding: 0
                        text: racine.q("Afficher le mot de passe", "Show password")
                        contentItem: Texte { leftPadding: voir.indicator.width + 8; text: voir.text; verticalAlignment: Text.AlignVCenter }
                    }
                    Texte { visible: ligne.r.entreprise && !ligne.r.connecte; width: parent.width; wrapMode: Text.Wrap; color: racine.gris; text: racine.q("Réseau d'entreprise : à configurer dans les réglages avancés.", "Enterprise network: set it up in advanced settings.") }
                    Texte { visible: ligne.erreur !== ""; width: parent.width; wrapMode: Text.Wrap; color: racine.alerte; text: ligne.erreur }
                    Row {
                        spacing: 8
                        Bouton {
                            visible: !ligne.r.connecte && !ligne.r.entreprise; principal: true
                            text: ligne.occupe ? racine.q("Connexion…", "Connecting…") : racine.q("Se connecter", "Connect")
                            enabled: racine.reseau.occupe === "" && (!ligne.demande || mdp.text.length >= 8)
                            onClicked: ligne.valider()
                        }
                        Bouton { visible: ligne.r.connecte; text: racine.q("Se déconnecter", "Disconnect"); enabled: racine.reseau.occupe === ""; onClicked: racine.reseau.deconnecter(ligne.modelData) }
                        Bouton { visible: ligne.r.connu; text: racine.q("Oublier", "Forget"); enabled: racine.reseau.occupe === ""; onClicked: racine.reseau.oublier(ligne.modelData) }
                    }
                }
            }
        }
    }
}
