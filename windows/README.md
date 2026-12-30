# Elite Dangerous : choix du compte et de l'affichage sous Windows

Script de lancement Steam pour Elite Dangerous : choisit le compte (CMDR)
et l'affichage (VR ou écran), puis lance le jeu avec [min-ed-launcher](https://github.com/rfvgyhn/min-ed-launcher).

## Installation

1. Téléchargez la [dernière version de min-ed-launcher](https://github.com/rfvgyhn/min-ed-launcher/releases)
   pour Windows.
2. Placez `MinEdLauncher.exe` et `ed-vr-launch.ps1` dans le dossier du jeu, à côté de `EDLaunch.exe`
   (Steam : *clic droit sur le jeu > Propriétés > Fichiers installés > Parcourir*).
3. Dans Steam : *Elite Dangerous > Propriétés > Général > Options de lancement* :

   ```
   cmd /c "powershell -NoProfile -ExecutionPolicy Bypass -File ed-vr-launch.ps1 %command% /edo"
   ```

   `/edo` lance Odyssey, `/edh4` lance Horizons.

`-ExecutionPolicy Bypass` ne vaut que pour ce lancement : le réglage de Windows n'est pas modifié.

## Utilisation

Pour jouer en VR, démarrez d'abord SteamVR. Lancez le jeu : une fenêtre à deux listes
déroulantes s'ouvre (à défaut, un menu texte).

La liste **Compte** propose :

- **Compte Steam** : le compte Frontier lié à votre compte Steam ;
- **vos profils Frontier** déjà enregistrés ;
- **+ Ajouter un compte Frontier** : demande un nom de profil, puis l'e-mail, le mot de
  passe et le code de vérification dans la console. Le profil apparaît ensuite dans le menu.

La liste **Affichage** propose **VR** (par défaut) ou **Écran**.

Cliquez sur *Lancer* pour démarrer. Annuler ne lance pas le jeu.

Les profils sont stockés par min-ed-launcher dans
`%LOCALAPPDATA%\min-ed-launcher\.frontier-<nom>.cred` (mot de passe chiffré par Windows).
Supprimez ce fichier pour retirer un compte du menu.

Si `MinEdLauncher.exe` est ailleurs, indiquez son chemin complet dans la variable
d'environnement Windows `MINED_LAUNCHER`.
