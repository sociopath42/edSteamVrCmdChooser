# Elite Dangerous VR : choix du compte sous Linux

Script de lancement Steam pour Elite Dangerous : choisit le compte (CMDR),
puis lance le jeu en VR avec [min-ed-launcher](https://github.com/rfvgyhn/min-ed-launcher).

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

Démarrez SteamVR, puis le jeu. Un menu (kdialog, zenity ou texte) propose :

- **Compte Steam** : le compte Frontier lié à votre compte Steam ;
- **vos profils Frontier** déjà enregistrés ;
- **+ Ajouter un compte Frontier** : demande un nom de profil, puis l'e-mail, le mot de
  passe et le code de vérification dans le terminal. Le profil apparaît ensuite dans le menu.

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
