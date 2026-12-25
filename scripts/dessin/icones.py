#!/usr/bin/env python3
"""Dessine les icônes des applications AIR OS (dessins originaux). Usage : icones.py dossier_de_sortie"""
import sys

B = 'fill="#fff"'
T = 'fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"'
# nom: (haut du dégradé, bas du dégradé, dessin sur 64x64)
ICONES = {
    "parametres": ("#5b6b80", "#2c3645", f'<path {T} d="M16 23h15M41 23h7M16 41h7M33 41h15"/><circle cx="36" cy="23" r="5" {B}/><circle cx="28" cy="41" r="5" {B}/>'),
    "fichiers": ("#ffcf4a", "#f59a0b", '<path fill="#fff" fill-opacity=".6" d="M14 21a4 4 0 0 1 4-4h9l5 5h14a4 4 0 0 1 4 4v6H14z"/><rect x="14" y="27" width="36" height="21" rx="4" fill="#fff"/><rect x="26" y="40" width="12" height="3.4" rx="1.700" fill="#f59a0b"/>'),
    "terminal": ("#2f3a4d", "#0c1220", f'<path {T} d="M17 23l9 9-9 9"/><path d="M32 42h15" fill="none" stroke="#45d2ff" stroke-width="3.400" stroke-linecap="round"/>'),
    "editeur": ("#38bdf8", "#0a6fd1", '<rect x="16" y="13" width="28" height="38" rx="4" fill="#fff"/><path d="M22 23h16M22 30h16M22 37h9" stroke="#0a86da" stroke-width="3" stroke-linecap="round"/><path d="M33 46l14-14 5 5-14 14-6 1z" fill="#ffc83d" stroke="#fff" stroke-width="1.500" stroke-linejoin="round"/>'),
    "photos": ("#34d6c3", "#0b84d8", '<rect x="13" y="16" width="38" height="32" rx="5" fill="#fff"/><circle cx="24" cy="26" r="4" fill="#ffc83d"/><path d="M17 43l10-11 7 7 5-5 8 9z" fill="#0b9fd0"/>'),
    "capture": ("#a78bfa", "#6d28d9", f'<path {T} d="M15 24v-5a4 4 0 0 1 4-4h5M40 15h5a4 4 0 0 1 4 4v5M49 40v5a4 4 0 0 1-4 4h-5M24 49h-5a4 4 0 0 1-4-4v-5"/><circle cx="32" cy="32" r="7" {B}/>'),
    "pdf": ("#fb7a63", "#d42a35", '<path d="M18 16a4 4 0 0 1 4-4h14l11 11v25a4 4 0 0 1-4 4H22a4 4 0 0 1-4-4z" fill="#fff"/><path d="M36 12v8a3 3 0 0 0 3 3h8z" fill="#ffc4bd"/><path d="M25 32h15M25 39h15M25 25h6" stroke="#d93a3f" stroke-width="3" stroke-linecap="round"/>'),
    "calculatrice": ("#4ade95", "#0d8f6a", '<rect x="17" y="12" width="30" height="40" rx="5" fill="#fff"/><rect x="22" y="17" width="20" height="9" rx="2" fill="#0fa277"/>' + "".join(f'<rect x="{22 + 7.5 * c}" y="{31 + 8 * l}" width="5" height="5" rx="1.500" fill="{"#ffb020" if c == 2 else "#8fb7aa"}"/>' for l in range(2) for c in range(3))),
    "magasin": ("#45b8ff", "#1c55e0", f'<path d="M15 25h34l-2.500 22a4 4 0 0 1-4 3.500h-21a4 4 0 0 1-4-3.500z" {B}/><path {T} d="M24 25v-3a8 8 0 0 1 16 0v3"/><path d="M32 31v12M26.500 38l5.500 5.500 5.500-5.500" fill="none" stroke="#1f69e6" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>'),
    "archives": ("#e6b17a", "#a8642b", '<rect x="13" y="15" width="38" height="11" rx="3" fill="#fff"/><path d="M16 29h32v17a4 4 0 0 1-4 4H20a4 4 0 0 1-4-4z" fill="#fff" fill-opacity=".85"/><rect x="26" y="34" width="12" height="4" rx="2" fill="#a8642b"/>'),
    "disques": ("#8ea2ba", "#46586e", '<rect x="13" y="19" width="38" height="26" rx="5" fill="#fff"/><path d="M13 35h38" stroke="#7b8fa6" stroke-width="2"/><circle cx="43" cy="40" r="2.200" fill="#22c55e"/><path d="M19 40h12" stroke="#7b8fa6" stroke-width="2.600" stroke-linecap="round"/>'),
    "taches": ("#22c1dc", "#0b5fa8", f'<path {T} d="M13 34h8l5-14 8 26 6-17 3 5h8"/>'),
    "installer": ("#45d2ff", "#0a78d4", f'<path {T} d="M32 14v22M23 28l9 9 9-9"/><path {T} d="M15 40v6a4 4 0 0 0 4 4h26a4 4 0 0 0 4-4v-6"/>'),
    "imprimantes": ("#7c93ab", "#34495e", '<path d="M21 13h22v11H21z" fill="#fff" fill-opacity=".7"/><rect x="13" y="24" width="38" height="18" rx="4" fill="#fff"/><path d="M21 36h22v15H21z" fill="#dbe7f3" stroke="#46607a" stroke-width="1.500"/><circle cx="45" cy="30" r="1.800" fill="#22c55e"/>'),
}


def svg(nom):
    haut, bas, dessin = ICONES[nom]
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">'
        f'<defs><linearGradient id="f" x1="0" y1="0" x2=".35" y2="1"><stop offset="0" stop-color="{haut}"/><stop offset="1" stop-color="{bas}"/></linearGradient>'
        '<linearGradient id="r" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".45"/><stop offset=".4" stop-color="#fff" stop-opacity="0"/></linearGradient></defs>'
        '<rect x="4" y="4" width="56" height="56" rx="15" fill="url(#f)"/>'
        f'<rect x="4.750" y="4.750" width="54.500" height="54.500" rx="14.250" fill="none" stroke="url(#r)" stroke-width="1.500"/>{dessin}</svg>\n')


if __name__ == "__main__":
    for n in ICONES:
        with open(f"{sys.argv[1]}/air-{n}.svg", "w", encoding="utf8") as f:
            f.write(svg(n))
