# Elite Dangerous : choix du compte et de l'affichage sous Linux

Script de lancement Steam pour Elite Dangerous : choisit le compte (CMDR)
et l'affichage (VR ou écran), puis lance le jeu avec [min-ed-launcher](https://github.com/rfvgyhn/min-ed-launcher).

## Installation

1. Téléchargez la [dernière version de min-ed-launcher](https://github.com/rfvgyhn/min-ed-launcher/releases)
   et placez `MinEdLauncher` dans le dossier du jeu, à côté de `EDLaunch.exe`.
2. Rendez les deux fichiers exécutables avec `chmod +x`.
3. Dans Steam : *Elite Dangerous > Propriétés > Général > Options de lancement* :

   ```
   /chemin/vers/ed-vr-launch.sh %command% /edo
   ```

   `/edo` lance Odyssey, `/edh4` lance Horizons.

## Utilisation

Pour jouer en VR, démarrez d'abord SteamVR. Lancez le jeu : une fenêtre zenity à deux listes
déroulantes s'ouvre (à défaut, deux fenêtres kdialog successives ou un menu texte).

La liste **Compte** propose :

- **Compte Steam** : le compte Frontier lié à votre compte Steam ;
- **vos profils Frontier** déjà enregistrés ;
- **+ Ajouter un compte Frontier** : demande un nom de profil, puis l'e-mail, le mot de
  passe et le code de vérification dans le terminal. Le profil apparaît ensuite dans le menu.

La liste **Affichage** propose **VR** (par défaut) ou **Écran**.

Annuler le menu ne lance pas le jeu.

Les profils sont stockés par min-ed-launcher dans `~/.config/min-ed-launcher/.frontier-<nom>.cred`.
**Sous Linux, le mot de passe n'y est pas chiffré** (fichier lisible par vous seul).
Supprimez ce fichier pour retirer un compte du menu.

## Options

À placer avant le script, par exemple `ED_TERMINAL=konsole /chemin/vers/ed-vr-launch.sh %command% /edo` :

| Variable         | Effet                                                                |
|------------------|----------------------------------------------------------------------|
| `ED_TERMINAL`    | Terminal à utiliser (sinon, le premier trouvé)                       |
| `MINED_LAUNCHER` | Chemin de `MinEdLauncher` s'il n'est pas à côté de `EDLaunch.exe`    |

Terminaux gérés : konsole, ptyxis, gnome-terminal, xfce4-terminal, alacritty, kitty, foot, xterm.
