import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Layouts
import "../commun"

Window {
    id: fen
    visible: true
    visibility: Window.FullScreen
    width: 1366; height: 768
    title: "AIR OS"
    color: "#0a3fd0"

    readonly property bool etroit: width < 820 && height > width
    readonly property real k: Math.max(16, Math.min(30, width * .011, height * .02))   // 1rem du modèle HTML
    readonly property color accent: "#0067c0"
    readonly property color texte: "#1a1a1a"
    readonly property color gris: "#5a5a5a"
    readonly property var d: outils.donnees
    readonly property var leReseau: reseau
    property int etape: 0          // 0 langue 1 clavier 2 nom 3 PIN 4 réseau 5 fuseau 6 applis 7 disque (ISO seulement) 8 récapitulatif 9 installation 10 fin
    property string langue: ""
    property var clavier: null
    property string nom: ""
    property string pin: ""
    property string fuseau: outils.fuseauActuel
    property var apps: []
    property var disques: null      // null : lecture en cours
    property string disque: ""      // vide : essayer sans installer
    property bool accord: false
    readonly property var disqueChoisi: (disques ?? []).find(x => x.chemin === disque) ?? null
    readonly property int nombreEtapes: outils.live ? 9 : 8
    function q(fr, en) { return langue === "fr" || langue === "" ? fr : en }
    function go(octets) { return Math.round(octets / 1e9) + q(" Go", " GB") }
    property string erreur: ""
    property int pourcent: 0
    property bool applique: false
    readonly property bool droiteGauche: ["ar", "he", "fa", "ur", "ps", "sd", "ug", "yi"].includes(langue)
    readonly property var toutesApps: ["Firefox", "VLC", "Discord", "Gmail", "Steam", "YouTube"]

    function t(i) { return (d.T[langue] ?? (langue === "" ? d.T.fr : d.T.en))[i] }
    function p(i) { return (d.P[langue] ?? (langue === "" ? d.P.fr : d.P.en))[i] }
    readonly property string titre: langue === "" ? "Quelle langue voulez-vous utiliser ?"
        : [t(1), t(3), t(4), t(6), p(0), p(3), p(13), q("Où installer AIR OS ?", "Where do you want to install AIR OS?"), p(7), t(9), disque !== "" ? q("AIR OS est installé", "AIR OS is installed") : p(9)][etape]
    readonly property bool pret: [langue !== "", clavier !== null, nomValide(saisie.text), saisie.text.length >= 4, true, true, true, disques !== null, disque === "" || accord, false, true][etape]

    function chiffres(s) { return (s.match(/\p{Nd}/gu) || []).length }
    function nomValide(s) { return s.trim() !== "" && chiffres(s) <= 2 }
    function aller(n) {
        etape = n
        saisie.text = n === 2 ? nom : ""
        if (n === 7) { disques = null; disque = ""; outils.lireDisques() }
        if (n === 8) accord = false
        liste.contentY = 0
        if (n === 5) Qt.callLater(() => fuseaux.positionViewAtIndex(Math.max(0, outils.fuseaux.indexOf(fuseau)), ListView.Center))
        if (n === 2 || n === 3) saisie.forceActiveFocus()
        glisse.restart()
    }
    function precedent() { if (etape > 0 && etape < 9) aller(etape === 8 && !outils.live ? 6 : etape - 1) }
    function suivant() {
        if (!pret) return
        if (etape === 2) nom = saisie.text.trim()
        if (etape === 3) pin = saisie.text
        if (etape === 8) { installer(); return }
        if (etape === 10) { disque !== "" ? outils.redemarrer() : outils.terminer(); return }
        aller(etape === 6 && !outils.live ? 8 : etape + 1)
    }
    function installer() {
        erreur = ""; pourcent = 0; applique = false
        aller(9)
        outils.appliquer(JSON.stringify({ langue: langue, clavier: clavier.x, nom: nom, pin: pin, fuseau: fuseau, apps: apps, disque: disque }))
    }
    Connections {
        target: outils
        function onFini(message) {
            if (message !== "") { fen.aller(8); fen.erreur = message; return }
            fen.applique = true
        }
        function onAvancement(n) { fen.pourcent = Math.max(fen.pourcent, n) }
        function onDisquesLus(liste) { fen.disques = liste }
        function onAuto(texte) {
            const c = JSON.parse(texte)
            fen.langue = c.langue; fen.clavier = fen.d.claviers.find(e => e.x === c.clavier); fen.nom = c.nom; fen.pin = c.pin; fen.fuseau = c.fuseau; fen.apps = c.apps
            fen.aller(c.etape ?? 8)
            if (c.disque) fen.disque = c.disque
            if (c.etape === undefined) fen.installer()
        }
    }
    // la barre attend la fin réelle : elle s'arrête à 95 % tant que tout n'est pas appliqué
    Timer {
        running: fen.etape === 9; repeat: true; interval: 40
        onTriggered: {
            if (fen.pourcent < (fen.applique ? 100 : fen.disque !== "" ? 0 : 95)) fen.pourcent++
            else if (fen.applique) fen.aller(10)
        }
    }

    component Texte: Text { color: fen.texte; font.family: "Inter"; font.pixelSize: fen.k * .9; textFormat: Text.PlainText }
    component Ligne: AbstractButton {
        id: l
        property bool choisi: false
        property string droite: ""
        property string image: ""
        property bool caseACocher: false
        property string police: "Inter"
        width: parent ? parent.width : 0
        height: fen.k * 3
        Accessible.name: text
        background: Rectangle {
            radius: 4
            color: l.choisi && !l.caseACocher ? "#ffffff" : l.down ? "#80ffffff" : l.hovered ? "#e6ffffff" : "#b3ffffff"
            border.color: l.visualFocus ? fen.texte : "#0f000000"
            Rectangle {
                visible: l.choisi && !l.caseACocher
                width: 3; height: l.choisi ? fen.k : 0; radius: 3; color: fen.accent
                anchors { verticalCenter: parent.verticalCenter; left: parent.left }
                Behavior on height { NumberAnimation { duration: 250; easing.type: Easing.OutExpo } }
            }
        }
        contentItem: RowLayout {
            spacing: fen.k
            Image { visible: l.image !== ""; source: l.image; Layout.leftMargin: fen.k; Layout.preferredWidth: fen.k * 1.75; Layout.preferredHeight: fen.k * 1.75; fillMode: Image.PreserveAspectFit; mipmap: true }
            Texte { text: l.text; font.family: l.police; Layout.fillWidth: true; Layout.leftMargin: l.image === "" ? fen.k : 0; elide: Text.ElideRight; horizontalAlignment: Text.AlignLeft }
            Texte { visible: !l.caseACocher; text: l.droite; color: fen.gris; font.pixelSize: fen.k * .8; Layout.rightMargin: fen.k }
            Rectangle {
                visible: l.caseACocher
                Layout.rightMargin: fen.k
                implicitWidth: fen.k * 1.25; implicitHeight: fen.k * 1.25; radius: 4
                color: l.choisi ? fen.accent : "#b3ffffff"; border.color: l.choisi ? fen.accent : "#73000000"
                Image { anchors.fill: parent; visible: l.choisi; source: "coche.svg"; sourceSize: Qt.size(60, 60) }
            }
        }
    }

    Image { id: fond; anchors.fill: parent; source: "file:///usr/share/wallpapers/AIR-OS/contents/images/1672x941.png"; fillMode: Image.PreserveAspectCrop }

    Rectangle {   // ombre portée douce
        anchors.fill: carte; anchors.margins: -1; anchors.topMargin: 6; anchors.bottomMargin: -10
        radius: 14; color: "#30001040"
    }
    Rectangle {
        id: carte
        anchors.centerIn: parent
        width: Math.min(fen.k * (fen.etroit ? 32 : 62), parent.width - 2 * fen.k)
        height: fen.etroit ? parent.height - 2 * fen.k : Math.min(fen.k * 37, parent.height - 2 * fen.k)
        color: "transparent"

        Item {   // acrylique : même fond, flouté, aligné sur l'écran (retrait de 3 px : coins arrondis)
            anchors.fill: parent; anchors.margins: 3; clip: true
            Image { x: -carte.x - 3; y: -carte.y - 3; width: fen.width; height: fen.height; source: "flou.jpg"; fillMode: Image.PreserveAspectCrop }
        }
        Rectangle { anchors.fill: parent; radius: 8; color: "#d9f0f5fb"; border.color: "#80ffffff" }

        GridLayout {
            anchors.fill: parent
            columns: fen.etroit ? 1 : 2; rowSpacing: 0; columnSpacing: 0
            Item {
                Layout.fillHeight: !fen.etroit; Layout.fillWidth: true
                Layout.preferredWidth: carte.width / 2
                Layout.preferredHeight: fen.etroit ? fen.k * 5 : -1
                Grid {
                    anchors.centerIn: fen.etroit ? undefined : parent
                    x: fen.etroit ? fen.k * 1.25 : x; y: fen.etroit ? fen.k * 1.4 : y
                    columns: fen.etroit ? 2 : 1; spacing: fen.k * 1.4
                    horizontalItemAlignment: Grid.AlignHCenter; verticalItemAlignment: Grid.AlignVCenter
                    Image { source: "file:///usr/share/air-os/logo.svg"; width: fen.k * (fen.etroit ? 4.6 : 13); height: width * 202 / 480; sourceSize: Qt.size(960, 404) }
                    Texte {
                        id: salut
                        property int n: 0
                        readonly property var mots: ["Bonjour", "Hello", "Hola", "Ciao", "こんにちは", "مرحبا", "Привет", "你好"]
                        text: fen.etape === 0 ? mots[n % mots.length] : "AIR OS"
                        font.family: "Inter Display"; font.weight: Font.DemiBold; font.pixelSize: fen.k * (fen.etroit ? 1.7 : 2.8)
                        transform: Translate { id: monte }
                        Timer { running: fen.etape === 0; repeat: true; interval: 2000; onTriggered: { salut.n++; apparait.restart() } }
                        ParallelAnimation {
                            id: apparait
                            NumberAnimation { target: salut; property: "opacity"; from: 0; to: 1; duration: 500 }
                            NumberAnimation { target: monte; property: "y"; from: 14; to: 0; duration: 500; easing.type: Easing.OutQuad }
                        }
                    }
                }
            }
            ColumnLayout {
                id: feuille
                Layout.fillHeight: true; Layout.fillWidth: true
                Layout.preferredWidth: carte.width / 2
                Layout.leftMargin: fen.k * (fen.etroit ? 1.25 : 1); Layout.rightMargin: fen.k * (fen.etroit ? 1.25 : 2.5)
                Layout.topMargin: fen.k * (fen.etroit ? 1.4 : 3); Layout.bottomMargin: fen.k * (fen.etroit ? 1.25 : 1.6)
                LayoutMirroring.enabled: fen.droiteGauche; LayoutMirroring.childrenInherit: true
                spacing: 0

                Texte {
                    text: fen.titre
                    Layout.fillWidth: true; wrapMode: Text.Wrap; horizontalAlignment: Text.AlignLeft
                    font.family: "Inter Display"; font.weight: Font.DemiBold; font.pixelSize: fen.k * (fen.etroit ? 1.5 : 1.75); lineHeight: 1.1
                    transform: Translate { id: dec1 }
                }
                Item {
                    id: zone
                    Layout.fillWidth: true; Layout.fillHeight: true
                    Layout.topMargin: fen.k * 1.4; Layout.bottomMargin: fen.k * 1.2
                    transform: Translate { id: dec2 }
                    ParallelAnimation {
                        id: glisse
                        NumberAnimation { target: dec1; property: "x"; from: 40; to: 0; duration: 400; easing.type: Easing.OutExpo }
                        NumberAnimation { target: dec2; property: "x"; from: 40; to: 0; duration: 450; easing.type: Easing.OutExpo }
                        NumberAnimation { target: zone; property: "opacity"; from: 0; to: 1; duration: 350 }
                    }

                    ListView {
                        anchors.fill: parent; clip: true; spacing: 4; visible: fen.etape === 0; boundsBehavior: Flickable.StopAtBounds
                        model: fen.d.langues; ScrollBar.vertical: ScrollBar { }
                        delegate: Ligne { required property var modelData; text: modelData.natif; police: modelData.c === "ko" ? "Baekmuk Dotum" : "Inter"; droite: modelData.fr; choisi: fen.langue === modelData.c; onClicked: fen.langue = modelData.c }
                    }
                    ListView {
                        anchors.fill: parent; clip: true; spacing: 4; visible: fen.etape === 1; boundsBehavior: Flickable.StopAtBounds
                        model: fen.d.claviers; ScrollBar.vertical: ScrollBar { }
                        delegate: Ligne { required property var modelData; text: modelData.n; choisi: fen.clavier !== null && fen.clavier.n === modelData.n; onClicked: fen.clavier = modelData }
                    }
                    ListView {
                        id: fuseaux
                        anchors.fill: parent; clip: true; spacing: 4; visible: fen.etape === 5; boundsBehavior: Flickable.StopAtBounds
                        model: outils.fuseaux; ScrollBar.vertical: ScrollBar { }
                        delegate: Ligne { required property string modelData; text: modelData; choisi: fen.fuseau === modelData; onClicked: fen.fuseau = modelData }
                    }
                    Flickable {
                        id: liste
                        anchors.fill: parent; clip: true; visible: ![0, 1, 5].includes(fen.etape); boundsBehavior: Flickable.StopAtBounds
                        contentHeight: pile.implicitHeight
                        Column {
                            id: pile
                            width: parent.width; spacing: 4
                            TextField {
                                id: saisie
                                visible: fen.etape === 2 || fen.etape === 3
                                width: parent.width; height: fen.k * 2.6
                                font.family: "Inter"; font.pixelSize: fen.k; color: fen.texte; leftPadding: fen.k * .75
                                echoMode: fen.etape === 3 ? TextInput.Password : TextInput.Normal
                                maximumLength: fen.etape === 3 ? 8 : 19
                                inputMethodHints: fen.etape === 3 ? Qt.ImhDigitsOnly : Qt.ImhNone
                                placeholderText: fen.etape === 3 ? "4 – 8" : ""; placeholderTextColor: fen.gris
                                onTextChanged: if (fen.etape === 3 && /[^0-9]/.test(text)) text = text.replace(/[^0-9]/g, "")
                                onAccepted: fen.suivant()
                                background: Rectangle {
                                    radius: 4; color: saisie.activeFocus ? "#ffffff" : "#d9ffffff"; border.color: "#0f000000"
                                    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 } height: saisie.activeFocus ? 2 : 1; color: saisie.activeFocus ? fen.accent : "#73000000" }
                                }
                            }
                            Texte { visible: fen.etape === 2; width: parent.width; wrapMode: Text.Wrap; topPadding: fen.k * .6; text: fen.t(5); color: fen.chiffres(saisie.text) > 2 ? "#c42b1c" : fen.gris }
                            AbstractButton {
                                id: ignorer
                                visible: fen.etape === 3
                                topPadding: fen.k * .6
                                onClicked: { fen.pin = ""; fen.aller(4) }
                                contentItem: Texte { text: fen.t(7); color: "#003e92"; padding: fen.k * .5; font.underline: ignorer.hovered || ignorer.visualFocus }
                            }
                            Texte { visible: fen.etape === 4; width: parent.width; wrapMode: Text.Wrap; color: fen.gris; text: fen.p(reseau.enLigne ? 1 : 2); bottomPadding: fen.k * .6 }
                            ListeWifi { visible: fen.etape === 4; width: parent.width; reseau: fen.leReseau; taille: fen.k * .9; carte: "#b3ffffff"; survol: "#ffffff"; trait: "#1a000000"; francais: fen.langue === "fr" }

                            // --- où installer
                            Texte { visible: fen.etape === 7 && fen.disques === null; color: fen.gris; text: fen.q("Recherche des disques…", "Looking for disks…") }
                            Ligne { visible: fen.etape === 7 && fen.disques !== null; text: fen.q("Essayer sans installer", "Try without installing"); droite: fen.q("Rien n'est gardé", "Nothing is kept"); choisi: fen.disque === ""; onClicked: fen.disque = "" }
                            Repeater {
                                model: fen.etape === 7 ? fen.disques ?? [] : []
                                delegate: Column {
                                    required property var modelData
                                    width: pile.width; spacing: 2
                                    Ligne { enabled: parent.modelData.assez; opacity: enabled ? 1 : .5; text: parent.modelData.nom; droite: fen.go(parent.modelData.taille); choisi: fen.disque === parent.modelData.chemin; onClicked: fen.disque = parent.modelData.chemin }
                                    Texte {
                                        width: parent.width; wrapMode: Text.Wrap; font.pixelSize: fen.k * .8; leftPadding: fen.k; bottomPadding: 4
                                        color: parent.modelData.windows ? "#c42b1c" : fen.gris
                                        text: !parent.modelData.assez ? fen.q("Trop petit : 12 Go minimum", "Too small: 12 GB minimum")
                                            : parent.modelData.windows ? fen.q("Attention : Windows ou des fichiers Windows sont sur ce disque", "Warning: Windows or Windows files are on this disk")
                                            : parent.modelData.vide ? fen.q("Disque vide", "Empty disk") : fen.q("Contient déjà des données", "Already contains data")
                                    }
                                }
                            }
                            Texte { visible: fen.etape === 7 && fen.disques !== null; width: parent.width; wrapMode: Text.Wrap; topPadding: fen.k * .4; color: fen.gris; text: fen.disques && fen.disques.length === 0 ? fen.q("Aucun disque libre trouvé.", "No available disk found.") : fen.q("Installer efface tout le disque choisi. Après l'installation, cette configuration n'apparaît plus.", "Installing erases the whole selected disk. After that, this setup no longer appears.") }
                            Ligne { visible: fen.etape === 6; text: fen.p(14); onClicked: fen.apps = [] }
                            Repeater {
                                model: fen.toutesApps
                                delegate: Ligne {
                                    required property string modelData
                                    visible: fen.etape === 6; text: modelData; image: "apps/" + modelData + ".png"; caseACocher: true
                                    choisi: fen.apps.includes(modelData)
                                    onClicked: fen.apps = fen.toutesApps.filter(a => a === modelData ? !choisi : fen.apps.includes(a))
                                }
                            }
                            Repeater {
                                model: fen.etape !== 8 ? [] : [fen.apps.join(", ") || "—", (fen.d.langues.find(l => l.c === fen.langue) ?? { natif: "" }).natif, fen.clavier ? fen.clavier.n : "", fen.nom, "PIN : " + fen.p(fen.pin ? 11 : 12), fen.fuseau]
                                delegate: Texte { required property string modelData; width: pile.width; wrapMode: Text.Wrap; topPadding: fen.k * .6; color: fen.gris; text: modelData }
                            }
                            Rectangle {
                                visible: fen.etape === 8 && fen.disque !== ""
                                width: parent.width; height: alerte.implicitHeight + fen.k * 1.4; radius: 4; color: "#fde7e9"; border.color: "#33c42b1c"
                                Column {
                                    id: alerte
                                    x: fen.k * .8; y: fen.k * .7; width: parent.width - 2 * x; spacing: fen.k * .5
                                    Texte {
                                        width: parent.width; wrapMode: Text.Wrap; font.weight: Font.DemiBold
                                        text: fen.disqueChoisi ? fen.q("Tout le disque « ", "The whole disk \"") + fen.disqueChoisi.nom + fen.q(" » (", "\" (") + fen.go(fen.disqueChoisi.taille) + fen.q(") sera effacé", ") will be erased") + (fen.disqueChoisi.windows ? fen.q(", Windows compris.", ", including Windows.") : ".") : ""
                                    }
                                    Texte { width: parent.width; wrapMode: Text.Wrap; text: fen.q("Vos fichiers sur ce disque seront perdus définitivement.", "Your files on this disk will be permanently lost.") }
                                    CheckBox {
                                        id: caseAccord
                                        width: parent.width; padding: 0; checked: fen.accord
                                        onToggled: fen.accord = checked
                                        text: fen.q("J'ai sauvegardé mes fichiers, effacer ce disque", "I have backed up my files, erase this disk")
                                        contentItem: Texte { leftPadding: caseAccord.indicator.width + 8; wrapMode: Text.Wrap; verticalAlignment: Text.AlignVCenter; text: caseAccord.text }
                                    }
                                }
                            }
                            Texte { visible: fen.etape === 8 && fen.erreur !== ""; width: parent.width; wrapMode: Text.Wrap; topPadding: fen.k * .6; color: "#c42b1c"; text: fen.erreur }
                            Rectangle {
                                visible: fen.etape === 9
                                width: parent.width; height: 4; radius: 4; color: "#1f000000"
                                Rectangle { height: 4; radius: 4; color: fen.accent; width: parent.width * fen.pourcent / 100 }
                            }
                            Texte { visible: fen.etape === 9; topPadding: fen.k * .6; color: fen.gris; text: fen.pourcent + " %" }
                            Texte { visible: fen.etape === 9 && fen.disque !== ""; width: parent.width; wrapMode: Text.Wrap; topPadding: fen.k * .6; color: fen.gris; text: fen.q("Gardez l'appareil allumé et branché.", "Keep the device on and plugged in.") }
                            Texte { visible: fen.etape === 10; width: parent.width; wrapMode: Text.Wrap; color: fen.gris; text: fen.disque !== "" ? fen.q("Redémarrez, puis retirez la clé USB ou l'ISO dès que l'écran s'éteint.", "Restart, then remove the USB drive or ISO as soon as the screen turns off.") : fen.nom }
                        }
                    }
                }
                RowLayout {
                    Layout.fillWidth: true; Layout.preferredHeight: fen.k * 2.25
                    Texte { visible: fen.etape < 9; text: (fen.etape === 8 ? fen.nombreEtapes : fen.etape + 1) + "/" + fen.nombreEtapes; color: fen.gris }
                    Item { Layout.fillWidth: true }
                    AbstractButton {
                        id: bRetour
                        visible: fen.etape > 0 && fen.etape < 9
                        implicitWidth: implicitContentWidth + 2 * fen.k; implicitHeight: fen.k * 2.25
                        onClicked: fen.precedent()
                        background: Rectangle { radius: 4; color: bRetour.hovered ? "#ffffff" : "#b3ffffff"; border.color: bRetour.visualFocus ? fen.texte : "#1a000000" }
                        contentItem: Texte { horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: fen.q("Retour", "Back") }
                    }
                    AbstractButton {
                        id: bSuivant
                        visible: fen.etape !== 9
                        enabled: fen.pret
                        implicitWidth: Math.max(fen.k * 8, implicitContentWidth + 2 * fen.k); implicitHeight: fen.k * 2.25
                        onClicked: fen.suivant()
                        background: Rectangle { radius: 4; color: !bSuivant.enabled ? "#38000000" : bSuivant.down ? "#3183ca" : bSuivant.hovered ? "#1975c5" : fen.accent; border.color: bSuivant.visualFocus ? fen.texte : "transparent"; border.width: 2 }
                        contentItem: Texte { color: "#ffffff"; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; text: fen.etape === 8 ? fen.p(8) : fen.etape === 10 ? (fen.disque !== "" ? fen.q("Redémarrer", "Restart") : fen.p(10)) : fen.t(2) }
                    }
                }
            }
        }
    }
}
