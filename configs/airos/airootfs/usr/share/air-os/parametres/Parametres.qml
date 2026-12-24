import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import QtQuick.Layouts

ApplicationWindow {
    id: fen
    visible: true
    width: Math.min(1080, Screen.desktopAvailableWidth * .92); height: Math.min(720, Screen.desktopAvailableHeight * .86)
    minimumWidth: 340; minimumHeight: 420
    title: "Paramètres"

    readonly property bool sombre: systeme.sombre
    readonly property bool etroit: width < 760
    readonly property color texte: sombre ? "#ffffff" : "#1a1a1a"
    readonly property color gris: sombre ? "#c5c5c5" : "#5a5a5a"
    readonly property color fond: sombre ? "#1f2329" : "#eaf3fb"
    readonly property color carte: sombre ? "#2b3037" : "#fbfdff"
    readonly property color survol: sombre ? "#343a42" : "#f1f7fc"
    readonly property color trait: sombre ? "#14ffffff" : "#12000000"
    readonly property color accent: sombre ? "#4cc2ff" : "#0067c0"
    readonly property color surAccent: sombre ? "#000000" : "#ffffff"
    property string page: pageInitiale
    property bool volet: false
    property string recherche: ""
    color: fond
    font.family: "Inter"
    font.pixelSize: 14

    // m : module système, ou « app:programme »
    readonly property var sections: [
        { id: "accueil", nom: "Accueil", lignes: [] },
        { id: "systeme", nom: "Système", lignes: [
            { t: "Affichage", d: "Écrans, résolution, échelle, orientation", m: "kcm_kscreen" },
            { t: "Éclairage nocturne", d: "Couleurs plus chaudes le soir", m: "kcm_nightlight" },
            { t: "Son", d: "Volume, sortie, micro", m: "kcm_pulseaudio" },
            { t: "Notifications", d: "Alertes et mode Ne pas déranger", m: "kcm_notifications" },
            { t: "Alimentation et batterie", d: "Veille, économie d'énergie", m: "kcm_powerdevilprofilesconfig" },
            { t: "Fenêtres multitâches", d: "Bureaux virtuels, bords d'écran", m: "kcm_kwin_virtualdesktops" },
            { t: "Stockage et disques", d: "Partitions et périphériques", m: "app:partitionmanager" },
            { t: "Gestionnaire des tâches", d: "Processeur, mémoire, applications ouvertes", m: "app:plasma-systemmonitor" },
            { t: "Tous les réglages avancés", d: "Ouvrir la liste complète du système", m: "app:systemsettings" }] },
        { id: "bluetooth", nom: "Bluetooth et appareils", lignes: [
            { t: "Bluetooth", d: "Appareils associés", m: "kcm_bluetooth" },
            { t: "Imprimantes", d: "Ajouter ou régler une imprimante", m: "kcm_printer_manager" },
            { t: "Souris", d: "Vitesse, boutons, défilement", m: "kcm_mouse" },
            { t: "Pavé tactile", d: "Toucher, gestes", m: "kcm_touchpad" },
            { t: "Écran tactile", d: "Associer l'écran tactile", m: "kcm_touchscreen" },
            { t: "Clavier", d: "Disposition AZERTY, QWERTY et autres", m: "kcm_keyboard" }] },
        { id: "reseau", nom: "Réseau et Internet", lignes: [
            { t: "Wi-Fi et connexions", d: "Réseaux, VPN, Ethernet", m: "kcm_networkmanagement" },
            { t: "Proxy", d: "Serveur intermédiaire", m: "kcm_proxy" }] },
        { id: "perso", nom: "Personnalisation", lignes: [
            { t: "Couleurs", d: "Couleur d'accentuation", m: "kcm_colors" },
            { t: "Fond d'écran", d: "Utiliser votre propre image", m: "kcm_wallpaper" },
            { t: "Icônes", d: "Style des icônes", m: "kcm_icons" },
            { t: "Polices", d: "Taille et style du texte", m: "kcm_fonts" },
            { t: "Curseur", d: "Taille et style du pointeur", m: "kcm_cursortheme" },
            { t: "Écran de verrouillage", d: "Délai et image", m: "kcm_screenlocker" },
            { t: "Animations et effets", d: "Transparence, flou, mouvements", m: "kcm_kwin_effects" }] },
        { id: "applis", nom: "Applications", lignes: [
            { t: "Installer des applications", d: "Magasin d'applications", m: "app:plasma-discover" },
            { t: "Applications par défaut", d: "Navigateur, courriel, vidéo", m: "kcm_componentchooser" },
            { t: "Ouverture des fichiers", d: "Quel programme ouvre quel fichier", m: "kcm_filetypes" },
            { t: "Démarrage", d: "Applications lancées à l'ouverture", m: "kcm_autostart" },
            { t: "Jeux Steam", d: "Bibliothèque de jeux, avec Proton", m: "app:steam" }] },
        { id: "comptes", nom: "Comptes", lignes: [
            { t: "Utilisateurs", d: "Nom, photo, mot de passe", m: "kcm_users" },
            { t: "Ouverture de session", d: "Écran de connexion", m: "kcm_plasmalogin" },
            { t: "Session", d: "Comportement à la fermeture", m: "kcm_smserver" }] },
        { id: "heure", nom: "Heure et langue", lignes: [
            { t: "Date et heure", d: "Fuseau horaire, réglage automatique", m: "kcm_clock" },
            { t: "Langue et région", d: "Langue d'affichage, formats", m: "kcm_regionandlang" },
            { t: "Orthographe", d: "Correcteur", m: "kcm_spellchecking" }] },
        { id: "access", nom: "Accessibilité", lignes: [
            { t: "Options d'accessibilité", d: "Touches rémanentes, lecteur d'écran", m: "kcm_access" },
            { t: "Clavier à l'écran", d: "Choisir le clavier virtuel", m: "kcm_virtualkeyboard" }] },
        { id: "securite", nom: "Confidentialité et sécurité", lignes: [
            { t: "Historique d'activité", d: "Fichiers et applications récents", m: "kcm_recentFiles" },
            { t: "Autorisations des applications", d: "Accès accordés aux applications", m: "kcm_app-permissions" }] },
        { id: "maj", nom: "Mise à jour", lignes: [
            { t: "Rechercher des mises à jour", d: "Système et applications", m: "app:plasma-discover" },
            { t: "Fréquence", d: "Mises à jour automatiques", m: "kcm_updates" }] }
    ]
    readonly property var section: sections.find(s => s.id === page) ?? sections[0]
    readonly property var resultats: {
        const q = recherche.trim().toLowerCase()
        if (q === "") return []
        let r = []
        for (const s of sections) for (const l of s.lignes)
            if ((l.t + " " + l.d + " " + s.nom).toLowerCase().includes(q) && systeme.existe(l.m)) r.push(l)
        return r
    }
    function icone(n) { return (sombre ? "sombre/" : "clair/") + n + ".svg" }
    function aller(id) { page = id; volet = false; champ.text = ""; defil.contentY = 0; glisse.restart() }

    component Texte: Text { color: fen.texte; font.family: "Inter"; font.pixelSize: 14 }
    component Carte: Rectangle {
        Layout.fillWidth: true
        radius: 4; color: fen.carte; border.color: fen.trait
    }
    component Bouton: Button {
        id: b
        property bool principal: false
        implicitHeight: 34; leftPadding: 16; rightPadding: 16
        contentItem: Texte { text: b.text; color: b.principal && b.enabled ? fen.surAccent : fen.texte; opacity: b.enabled ? 1 : .5; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        background: Rectangle {
            radius: 4; border.color: b.visualFocus ? fen.texte : fen.trait; border.width: b.visualFocus ? 2 : 1
            color: b.principal && b.enabled ? fen.accent : b.hovered ? fen.survol : fen.carte
            opacity: b.principal && b.hovered ? .9 : 1
        }
    }
    component Bascule: Switch {
        id: s
        implicitWidth: 44; implicitHeight: 40
        indicator: Rectangle {
            x: 2; anchors.verticalCenter: parent.verticalCenter
            width: 40; height: 20; radius: 10
            color: s.checked ? fen.accent : "transparent"
            border.color: s.visualFocus ? fen.texte : s.checked ? fen.accent : fen.gris
            Rectangle {
                y: 4; width: 12; height: 12; radius: 6
                x: s.checked ? 24 : 4
                color: s.checked ? fen.surAccent : fen.gris
                Behavior on x { NumberAnimation { duration: 120 } }
            }
        }
        contentItem: null
    }
    component LigneModule: AbstractButton {
        id: l
        property var info
        Layout.fillWidth: true
        implicitHeight: 64
        visible: systeme.existe(info.m)
        onClicked: systeme.ouvrir(info.m)
        Accessible.name: info.t
        background: Rectangle { radius: 4; color: l.hovered ? fen.survol : fen.carte; border.color: l.visualFocus ? fen.texte : fen.trait }
        contentItem: RowLayout {
            ColumnLayout {
                Layout.leftMargin: 16; Layout.fillWidth: true; spacing: 2
                Texte { text: l.info.t; Layout.fillWidth: true; elide: Text.ElideRight }
                Texte { text: l.info.d; color: fen.gris; font.pixelSize: 12; Layout.fillWidth: true; elide: Text.ElideRight }
            }
            Image { source: fen.icone("fleche"); Layout.rightMargin: 16; sourceSize: Qt.size(32, 32); Layout.preferredWidth: 16; Layout.preferredHeight: 16 }
        }
    }
    component LigneOption: Carte {
        property alias titre: ti.text
        property alias detail: de.text
        default property alias contenu: droite.data
        implicitHeight: Math.max(64, col.implicitHeight + 24)
        RowLayout {
            anchors.fill: parent; anchors.leftMargin: 16; anchors.rightMargin: 16; spacing: 12
            ColumnLayout {
                id: col
                Layout.fillWidth: true; spacing: 2
                Texte { id: ti; Layout.fillWidth: true; wrapMode: Text.Wrap }
                Texte { id: de; color: fen.gris; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.Wrap }
            }
            Row { id: droite; spacing: 8 }
        }
    }
    component Titre: Texte { font.weight: Font.DemiBold; Layout.topMargin: 12; Layout.bottomMargin: 2 }

    component Navigation: ColumnLayout {
        spacing: 2
        Row {
            Layout.margins: 10; Layout.bottomMargin: 14
            spacing: 12
            Image { source: "file:///usr/share/air-os/logo.svg"; width: 52; height: 22; sourceSize: Qt.size(208, 88); anchors.verticalCenter: parent.verticalCenter }
            Column {
                Texte { text: systeme.appareil; font.weight: Font.DemiBold }
                Texte { text: systeme.version; color: fen.gris; font.pixelSize: 12 }
            }
        }
        Repeater {
            model: fen.sections
            delegate: AbstractButton {
                id: n
                required property var modelData
                readonly property bool actif: fen.page === modelData.id && fen.recherche === ""
                Layout.fillWidth: true
                implicitHeight: 38
                onClicked: fen.aller(modelData.id)
                Accessible.name: modelData.nom
                background: Rectangle {
                    radius: 4
                    color: n.actif || n.hovered ? (fen.sombre ? "#1affffff" : "#b3ffffff") : "transparent"
                    border.color: n.visualFocus ? fen.texte : "transparent"
                    Rectangle { visible: n.actif; width: 3; height: 16; radius: 2; color: fen.accent; anchors.verticalCenter: parent.verticalCenter }
                }
                contentItem: Row {
                    leftPadding: 12; spacing: 14
                    Image { source: fen.icone(n.modelData.id); width: 18; height: 18; sourceSize: Qt.size(36, 36); anchors.verticalCenter: parent.verticalCenter }
                    Texte { text: n.modelData.nom; anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
        Item { Layout.fillHeight: true }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Flickable {
            visible: !fen.etroit
            Layout.preferredWidth: 280; Layout.fillHeight: true
            contentHeight: nav.implicitHeight + 24; clip: true
            boundsBehavior: Flickable.StopAtBounds
            Navigation { id: nav; x: 12; y: 12; width: 256 }
        }

        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true
            spacing: 0
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: fen.etroit ? 12 : 24; Layout.bottomMargin: 0
                spacing: 8
                AbstractButton {
                    visible: fen.etroit
                    implicitWidth: 44; implicitHeight: 40
                    onClicked: fen.volet = true
                    Accessible.name: "Menu"
                    contentItem: Item { Image { anchors.centerIn: parent; source: fen.icone("menu"); width: 20; height: 20; sourceSize: Qt.size(40, 40) } }
                }
                TextField {
                    id: champ
                    Layout.fillWidth: true; Layout.maximumWidth: 420
                    implicitHeight: 40; leftPadding: 40
                    placeholderText: "Rechercher un paramètre"
                    placeholderTextColor: fen.gris; color: fen.texte; font.family: "Inter"; font.pixelSize: 14
                    onTextChanged: fen.recherche = text
                    background: Rectangle {
                        radius: 4; color: fen.carte; border.color: fen.trait
                        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 1 } height: champ.activeFocus ? 2 : 1; color: champ.activeFocus ? fen.accent : fen.gris }
                        Image { x: 12; anchors.verticalCenter: parent.verticalCenter; source: fen.icone("loupe"); width: 16; height: 16; sourceSize: Qt.size(32, 32) }
                    }
                }
            }
            Flickable {
                id: defil
                Layout.fillWidth: true; Layout.fillHeight: true; Layout.topMargin: 12
                contentHeight: contenu.implicitHeight + 40
                clip: true; boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { }

                ColumnLayout {
                    id: contenu
                    x: fen.etroit ? 12 : 24
                    width: Math.min(defil.width - 2 * x, 900)
                    spacing: 4
                    transform: Translate { id: dec }
                    ParallelAnimation {
                        id: glisse
                        NumberAnimation { target: dec; property: "x"; from: 40; to: 0; duration: 400; easing.type: Easing.OutExpo }
                        NumberAnimation { target: contenu; property: "opacity"; from: 0; to: 1; duration: 250 }
                    }

                    Texte {
                        text: fen.recherche !== "" ? "Résultats" : fen.section.nom
                        font.pixelSize: 28; font.weight: Font.DemiBold
                        Layout.bottomMargin: 12
                    }

                    // --- recherche
                    Repeater { model: fen.resultats; delegate: LigneModule { required property var modelData; info: modelData } }
                    Texte { visible: fen.recherche.trim() !== "" && fen.resultats.length === 0; text: "Aucun paramètre trouvé"; color: fen.gris }

                    // --- accueil
                    ColumnLayout {
                        visible: fen.recherche === "" && fen.page === "accueil"
                        Layout.fillWidth: true; spacing: 4
                        Carte {
                            implicitHeight: 150; clip: true
                            Image { anchors.fill: parent; anchors.margins: 1; source: systeme.fonds.length ? systeme.fonds[0].image : ""; fillMode: Image.PreserveAspectCrop }
                            Row {
                                x: 24; anchors.verticalCenter: parent.verticalCenter; spacing: 20
                                Image { source: "file:///usr/share/air-os/logo.svg"; width: 114; height: 48; sourceSize: Qt.size(456, 192); anchors.verticalCenter: parent.verticalCenter }
                                Column {
                                    anchors.verticalCenter: parent.verticalCenter; spacing: 2
                                    Texte { text: systeme.version; color: "#ffffff"; font.pixelSize: 24; font.weight: Font.DemiBold }
                                    Texte { text: systeme.appareil; color: "#ffffff" }
                                }
                            }
                        }
                        Titre { text: "Réglages rapides" }
                    }
                    // --- thème + tactile, repris sur plusieurs pages
                    LigneOption {
                        visible: fen.recherche === "" && (fen.page === "accueil" || fen.page === "perso")
                        titre: "Mode sombre"; detail: "Change les fenêtres, la barre et les menus"
                        Bascule { checked: systeme.sombre; enabled: !systeme.enCours.includes("theme"); onToggled: { systeme.choisirTheme(checked); checked = Qt.binding(() => systeme.sombre) } Accessible.name: "Mode sombre" }
                    }
                    LigneOption {
                        visible: fen.recherche === "" && ["accueil", "access", "bluetooth"].includes(fen.page)
                        titre: "Mode tactile"; detail: "Clavier à l'écran et boutons plus grands, pour tablette et téléphone"
                        Bascule { checked: systeme.tactile; enabled: !systeme.enCours.includes("tactile"); onToggled: { systeme.modeTactile(checked); checked = Qt.binding(() => systeme.tactile) } Accessible.name: "Mode tactile" }
                    }
                    ColumnLayout {
                        visible: fen.recherche === "" && (fen.page === "accueil" || fen.page === "perso")
                        Layout.fillWidth: true; spacing: 4
                        Titre { text: "Fond d'écran" }
                        Flow {
                            Layout.fillWidth: true; spacing: 8
                            Repeater {
                                model: systeme.fonds
                                delegate: AbstractButton {
                                    id: vignette
                                    required property var modelData
                                    required property int index
                                    width: 176; height: 99
                                    onClicked: systeme.choisirFond(modelData.chemin)
                                    Accessible.name: "Fond d'écran " + (index + 1)
                                    contentItem: Image { source: vignette.modelData.image; fillMode: Image.PreserveAspectCrop; sourceSize.width: 352 }
                                    background: null
                                    Rectangle { anchors.fill: parent; color: "transparent"; border.width: vignette.hovered || vignette.visualFocus ? 3 : 1; border.color: vignette.hovered || vignette.visualFocus ? fen.accent : fen.trait }
                                }
                            }
                        }
                        Item { implicitHeight: 8 }
                    }
                    // --- applications : programmes Windows et Linux
                    ColumnLayout {
                        visible: fen.recherche === "" && fen.page === "applis"
                        Layout.fillWidth: true; spacing: 4
                        Titre { text: "Programmes Windows et Linux"; Layout.topMargin: 0 }
                        LigneOption {
                            titre: "Proton, pour les fichiers .exe et .msi"
                            detail: systeme.proton ? "Installé. Double-cliquez sur un .exe pour l'ouvrir."
                                  : systeme.enCours.includes("proton") ? "Téléchargement en cours, gardez Internet actif…"
                                  : "S'installe au premier .exe ouvert, ou maintenant. Internet nécessaire."
                            Bouton { visible: !systeme.proton; principal: true; text: systeme.enCours.includes("proton") ? "Installation…" : "Installer"; enabled: !systeme.enCours.includes("proton"); onClicked: systeme.installerProton() }
                        }
                        LigneOption {
                            titre: "Ouvrir un programme"
                            detail: "Windows : .exe, .msi. Linux : .AppImage, .run, binaire."
                            Bouton { text: "Choisir un fichier"; onClicked: choix.open() }
                        }
                        Titre { text: "Applications" }
                    }
                    // --- modules
                    Repeater {
                        model: fen.recherche === "" ? fen.section.lignes : []
                        delegate: LigneModule { required property var modelData; info: modelData }
                    }
                    // --- informations système
                    ColumnLayout {
                        visible: fen.recherche === "" && (fen.page === "systeme" || fen.page === "accueil")
                        Layout.fillWidth: true; spacing: 4
                        Titre { text: "Informations système" }
                        Carte {
                            implicitHeight: infos.implicitHeight + 28
                            GridLayout {
                                id: infos
                                x: 16; y: 14; width: parent.width - 32
                                columns: fen.etroit ? 1 : 2; columnSpacing: 24; rowSpacing: fen.etroit ? 2 : 8
                                Repeater {
                                    model: systeme.details.reduce((a, e) => a.concat([{ t: e.nom, g: true }, { t: e.valeur, g: false }]), [])
                                    delegate: Texte { required property var modelData; text: modelData.t; color: modelData.g ? fen.gris : fen.texte; Layout.fillWidth: !modelData.g || fen.etroit; Layout.bottomMargin: fen.etroit && !modelData.g ? 8 : 0; wrapMode: Text.Wrap }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // --- volet de navigation sur petit écran
    Rectangle {
        anchors.fill: parent; color: "#60000000"; visible: opacity > 0
        opacity: fen.volet && fen.etroit ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
        MouseArea { anchors.fill: parent; onClicked: fen.volet = false }
        Rectangle {
            width: Math.min(290, parent.width - 48); height: parent.height; color: fen.fond
            x: fen.volet ? 0 : -width
            Behavior on x { NumberAnimation { duration: 300; easing.type: Easing.OutExpo } }
            MouseArea { anchors.fill: parent }
            Flickable { anchors.fill: parent; contentHeight: nav2.implicitHeight + 24; clip: true; Navigation { id: nav2; x: 12; y: 12; width: parent.width - 24 } }
        }
    }

    // --- message d'erreur
    Rectangle {
        id: bulle
        property alias texte: msg.text
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 20 }
        width: Math.min(parent.width - 24, 560); height: msg.implicitHeight + 28; radius: 4
        color: fen.sombre ? "#442726" : "#fde7e9"; border.color: fen.trait
        visible: false
        Texte { id: msg; anchors.centerIn: parent; width: parent.width - 32; wrapMode: Text.Wrap }
        Timer { id: fermeture; interval: 7000; onTriggered: bulle.visible = false }
    }
    Connections { target: systeme; function onErreur(m) { bulle.texte = m; bulle.visible = true; fermeture.restart() } }

    FileDialog {
        id: choix
        title: "Choisir un programme"
        nameFilters: ["Programmes (*.exe *.msi *.AppImage *.appimage *.run *.sh)", "Tous les fichiers (*)"]
        onAccepted: systeme.lancerProgramme(selectedFile)
    }
}
