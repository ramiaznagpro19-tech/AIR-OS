// Barre des taches AIR OS : logo a gauche, applications au centre, horloge a droite
var barre = new Panel;
barre.location = "bottom";
barre.height = 48;
barre.floating = false;

barre.addWidget("org.airos.demarrer");
barre.addWidget("org.kde.plasma.panelspacer");
var taches = barre.addWidget("org.kde.plasma.icontasks");
taches.currentConfigGroup = ["General"];
taches.writeConfig("launchers", ["applications:firefox.desktop", "applications:org.kde.dolphin.desktop", "applications:air-parametres.desktop", "applications:vlc.desktop", "applications:steam.desktop"]);
barre.addWidget("org.kde.plasma.panelspacer");
var zone = barre.addWidget("org.kde.plasma.systemtray");
// a cote de l'horloge : seulement reseau, son et batterie. Le reste va dans la fleche.
var interieur = desktopById(zone.readConfig("SystrayContainmentId"));
if (interieur) {
    interieur.currentConfigGroup = ["General"];
    interieur.writeConfig("shownItems", ["org.kde.plasma.networkmanagement", "org.kde.plasma.volume"]);
    interieur.writeConfig("hiddenItems", ["org.kde.plasma.devicenotifier", "org.kde.plasma.brightness", "org.kde.plasma.clipboard", "org.kde.plasma.bluetooth", "org.kde.plasma.notifications", "org.kde.plasma.keyboardlayout", "org.kde.plasma.keyboardindicator", "org.kde.plasma.manage-inputmethod", "org.kde.plasma.mediacontroller", "org.kde.plasma.printmanager", "org.kde.plasma.cameraindicator", "org.kde.kscreen", "org.kde.plasma.vault", "org.kde.plasma.weather", "org.kde.discover.notifier", "Discover Notifier_org.kde.DiscoverNotifier"]);
}
var horloge = barre.addWidget("org.kde.plasma.digitalclock");
horloge.currentConfigGroup = ["Appearance"];
horloge.writeConfig("showDate", true);
horloge.writeConfig("dateFormat", "custom");
horloge.writeConfig("customDateFormat", "dd/MM/yyyy");
horloge.writeConfig("dateDisplayFormat", 2);
horloge.writeConfig("autoFontAndSize", false);
horloge.writeConfig("fontSize", 9);
horloge.writeConfig("fontFamily", "Inter");

var bureaux = desktopsForActivity(currentActivity());
for (var i = 0; i < bureaux.length; i++) {
    bureaux[i].wallpaperPlugin = "org.kde.image";
    bureaux[i].currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    bureaux[i].writeConfig("Image", "file:///usr/share/wallpapers/AIR-OS/");
}
