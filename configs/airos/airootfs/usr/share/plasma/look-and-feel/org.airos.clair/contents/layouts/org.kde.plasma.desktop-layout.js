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
barre.addWidget("org.kde.plasma.systemtray");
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
