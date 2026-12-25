"""Briques partagées par la configuration et les Paramètres d'AIR OS."""
import json
import os
import re
import subprocess
import threading

from PyQt6.QtCore import QObject, QTimer, pyqtProperty, pyqtSignal, pyqtSlot

ENV = {**os.environ, "LC_ALL": "C.UTF-8"}


def executer(*cmd, entree=None, delai=60):
    """Lance une commande et renvoie (code, sortie, erreurs), sans jamais lever d'exception."""
    try:
        r = subprocess.run(cmd, input=entree, capture_output=True, text=True, timeout=delai, env=ENV, errors="replace")
        return r.returncode, r.stdout.strip(), r.stderr.strip()
    except (OSError, subprocess.SubprocessError) as e:
        return 1, "", str(e)


def detacher(*cmd):
    """Ouvre un programme indépendant. Renvoie False s'il n'existe pas."""
    try:
        subprocess.Popen(cmd, start_new_session=True, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return True
    except OSError:
        return False


def administrateur(demande):
    """Applique un réglage système : pkexec demande le code PIN quand il y en a un."""
    return executer("pkexec", "/usr/local/bin/air-configurer-systeme", entree=json.dumps(demande), delai=300)


class Fond(QObject):
    """Exécute un travail hors de l'interface, puis rappelle dans le fil principal."""

    _retour = pyqtSignal(object, object)

    def __init__(self):
        super().__init__()
        self._retour.connect(lambda suite, valeur: suite(valeur))

    def en_fond(self, travail, suite):
        threading.Thread(target=lambda: self._retour.emit(suite, travail()), daemon=True).start()


def champs(ligne):
    """Découpe une ligne « nmcli -t » : les deux-points des valeurs y sont précédés d'une barre oblique inverse."""
    return [re.sub(r"\\(.)", r"\1", c) for c in re.split(r"(?<!\\):", ligne)]


def lire_wifi():
    etat = {"carte": False, "actif": False, "cable": False, "reseaux": []}
    for l in executer("nmcli", "-t", "-f", "DEVICE,TYPE,STATE", "device")[1].splitlines():
        c = champs(l)
        if len(c) < 3:
            continue
        if c[1] == "wifi" and c[2] != "unmanaged":
            etat["carte"] = True
        if c[1] == "ethernet" and c[2] == "connected":
            etat["cable"] = True
    if not etat["carte"]:
        return etat
    etat["actif"] = executer("nmcli", "-t", "radio", "wifi")[1] == "enabled"
    connus = {champs(l)[0] for l in executer("nmcli", "-t", "-f", "NAME,TYPE", "connection", "show")[1].splitlines() if l.endswith("wireless")}
    vus = {}
    for l in executer("nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY,MODE", "device", "wifi", "list", "--rescan", "no")[1].splitlines():
        c = champs(l)
        if len(c) < 5 or not c[1]:
            continue
        n = {"ssid": c[1], "signal": int(c[2] or 0), "securise": bool(c[3].strip("- ")), "entreprise": "802.1X" in c[3],
             "connecte": c[0] == "*", "connu": c[1] in connus}
        a = vus.get(c[1])
        if a is None or n["connecte"] or (n["signal"] > a["signal"] and not a["connecte"]):
            vus[c[1]] = n
    etat["reseaux"] = sorted(vus.values(), key=lambda n: (not n["connecte"], -n["signal"]))
    return etat


def connecter_wifi(ssid, motdepasse, connu):
    """Renvoie un message d'erreur, ou une chaîne vide si la connexion est établie."""
    if connu and not motdepasse:
        code, _, err = executer("nmcli", "--wait", "45", "connection", "up", "id", ssid)
    else:
        if connu:
            executer("nmcli", "connection", "delete", "id", ssid)
        cmd = ["nmcli", "--wait", "45", "device", "wifi", "connect", ssid]
        code, _, err = executer(*cmd, *(["password", motdepasse] if motdepasse else []))
        if code:
            executer("nmcli", "connection", "delete", "id", ssid)
    if not code:
        return ""
    e = err.lower()
    if "secrets" in e or "psk" in e or "802-1x" in e:
        return "Mot de passe incorrect."
    if "no network" in e:
        return "Ce réseau n'est plus à portée."
    if "timeout" in e or "ip configuration" in e:
        return "Le réseau ne répond pas. Rapprochez-vous de la box puis réessayez."
    return "Connexion impossible. " + err[-120:]


class Reseau(Fond):
    change = pyqtSignal()

    def __init__(self):
        super().__init__()
        self._etat = {"carte": False, "actif": False, "cable": False, "reseaux": []}
        self._occupe, self._erreur, self._ssid = "", "", ""
        self._lecture = False
        self._minuteur = QTimer(self, interval=4000, timeout=self.lire)
        self._compte = 0

    @pyqtProperty("QVariant", notify=change)
    def etat(self):
        return self._etat

    @pyqtProperty(str, notify=change)
    def occupe(self):
        return self._occupe

    @pyqtProperty(str, notify=change)
    def erreur(self):
        return self._erreur

    @pyqtProperty(str, notify=change)
    def ssidErreur(self):
        return self._ssid

    @pyqtProperty(bool, notify=change)
    def enLigne(self):
        return self._etat["cable"] or any(r["connecte"] for r in self._etat["reseaux"])

    @pyqtSlot(bool)
    def surveiller(self, actif):
        if actif:
            self.lire()
            self._minuteur.start()
        else:
            self._minuteur.stop()

    @pyqtSlot()
    def lire(self):
        if self._lecture:
            return
        self._lecture = True
        self._compte += 1
        analyser = self._compte % 4 == 1

        def travail():
            if analyser:
                executer("nmcli", "device", "wifi", "rescan", delai=15)
            return lire_wifi()

        def suite(etat):
            self._lecture = False
            if etat != self._etat:
                self._etat = etat
                self.change.emit()
        self.en_fond(travail, suite)

    def _agir(self, nom, travail):
        if self._occupe:
            return
        self._occupe, self._erreur, self._ssid = nom, "", nom
        self.change.emit()

        def suite(r):
            self._erreur, self._etat = r
            self._occupe = ""
            self.change.emit()
        self.en_fond(lambda: (travail() or "", lire_wifi()), suite)

    @pyqtSlot(str, str, bool)
    def connecter(self, ssid, motdepasse, connu):
        self._agir(ssid, lambda: connecter_wifi(ssid, motdepasse, connu))

    @pyqtSlot(str)
    def deconnecter(self, ssid):
        self._agir(ssid, lambda: executer("nmcli", "connection", "down", "id", ssid)[2])

    @pyqtSlot(str)
    def oublier(self, ssid):
        self._agir(ssid, lambda: executer("nmcli", "connection", "delete", "id", ssid)[2])

    @pyqtSlot(bool)
    def activer(self, actif):
        self._agir("Wi-Fi", lambda: executer("nmcli", "radio", "wifi", "on" if actif else "off")[2])
