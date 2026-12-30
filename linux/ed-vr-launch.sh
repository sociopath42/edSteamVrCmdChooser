#!/usr/bin/env bash
#
# Choisit le compte (CMDR) et l'affichage (VR ou écran), puis lance
# Elite Dangerous via min-ed-launcher.
# https://github.com/rfvgyhn/min-ed-launcher
#
# Options de lancement Steam :
#   /chemin/vers/ed-vr-launch.sh %command% /edo
#
# Variables facultatives (à placer avant le script dans les options Steam) :
#   ED_TERMINAL    terminal à utiliser (konsole, ptyxis, gnome-terminal, ...)
#   MINED_LAUNCHER chemin de MinEdLauncher s'il n'est pas à côté de EDLaunch.exe

set -uo pipefail

SELF=$(readlink -f -- "${BASH_SOURCE[0]}")
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/min-ed-launcher"
TITLE="Elite Dangerous"
STEAM_LABEL="Compte Steam"
NEW_LABEL="+ Ajouter un compte Frontier"
MODES=("VR" "Écran")
TERMINALS=(konsole ptyxis gnome-terminal xfce4-terminal alacritty kitty foot xterm)

have() { command -v "$1" >/dev/null 2>&1; }

# Les bibliothèques injectées par Steam empêchent les programmes du système
# (terminal, zenity, kdialog) de démarrer.
clean() { env -u LD_LIBRARY_PATH -u LD_PRELOAD "$@"; }

notify_error() {
    echo "ERREUR : $1" >&2
    if have kdialog; then clean kdialog --title "$TITLE" --error "$1"
    elif have zenity; then clean zenity --error --title="$TITLE" --text="$1"
    fi
}

# Erreur affichée dans le terminal, qui se fermerait sinon aussitôt.
die() {
    echo "ERREUR : $1" >&2
    read -rp "Appuyez sur Entrée pour fermer..."
    exit 1
}

# Menu texte ; code de retour non nul si annulation.
choose_text() {
    local PS3="$1 (numéro, Ctrl+D pour annuler) : " item
    shift
    select item in "$@"; do
        [[ -n $item ]] && { printf '%s\n' "$item"; return 0; }
    done
    return 1
}

# Demande le compte (parmi les arguments) et le mode, placés dans $choice et
# $mode ; code de retour non nul si annulation.
choose() {
    local account_prompt="Quel compte utiliser ?" mode_prompt="Quel affichage ?"
    local item answer status args=()

    # zenity d'abord : lui seul réunit les deux listes dans une même fenêtre.
    if have zenity; then
        while true; do
            answer=$(IFS='|'; clean zenity --forms --title="$TITLE" --width=420 \
                --text="Compte et affichage" --separator='|' \
                --add-combo="Compte" --combo-values="$*" \
                --add-combo="Affichage" --combo-values="${MODES[*]}" 2>/dev/null)
            status=$?
            ((status == 1)) && return 1
            ((status == 0)) || break # zenity inutilisable : méthode suivante
            choice=${answer%%|*} mode=${answer#*|}
            # Selon la version, une liste non touchée peut rester vide.
            [[ -n ${choice// /} && -n ${mode// /} ]] && return 0
            clean zenity --error --title="$TITLE" \
                --text="Choisissez un compte et un affichage." 2>/dev/null
        done
    fi
    if have kdialog; then
        for item in "$@"; do args+=("$item" "$item"); done
        choice=$(clean kdialog --title "$TITLE" --menu "$account_prompt" "${args[@]}" 2>/dev/null) &&
            mode=$(clean kdialog --title "$TITLE" --combobox "$mode_prompt" "${MODES[@]}" \
                --default "${MODES[0]}" 2>/dev/null)
        return
    fi
    choice=$(choose_text "$account_prompt" "$@") &&
        mode=$(choose_text "$mode_prompt" "${MODES[@]}")
}

ask_profile_name() {
    local name
    while true; do
        read -rp "Nom du nouveau profil (lettres, chiffres, - et _) : " name || return 1
        # min-ed-launcher enregistre les profils en minuscules
        name=${name,,}
        [[ $name =~ ^[a-z0-9][a-z0-9_-]*$ ]] && { printf '%s\n' "$name"; return 0; }
        echo "Nom invalide." >&2
    done
}

find_launcher() {
    local arg path
    if [[ -n ${MINED_LAUNCHER:-} ]]; then
        printf '%s\n' "$MINED_LAUNCHER"
        return
    fi
    for arg in "$@"; do
        if [[ ${arg,,} == */edlaunch.exe ]]; then
            path="${arg%/*}/MinEdLauncher"
            [[ -f $path ]] && { printf '%s\n' "$path"; return; }
        fi
    done
    printf '%s\n' "${SELF%/*}/MinEdLauncher"
}

open_terminal() {
    local term=${ED_TERMINAL:-} t
    if [[ -z $term ]]; then
        for t in "${TERMINALS[@]}"; do have "$t" && { term=$t; break; }; done
    fi
    if [[ -z $term ]] || ! have "$term"; then
        echo "Terminal introuvable : ${term:-${TERMINALS[*]}}" >&2
        return 127
    fi
    # Le terminal doit rester au premier plan, sinon Steam croit le jeu terminé.
    case ${term##*/} in
        gnome-terminal) clean "$term" --wait -- "$@" ;;
        ptyxis)         clean "$term" --standalone -- "$@" ;;
        xfce4-terminal) clean "$term" --disable-server -x "$@" ;;
        kitty | foot)   clean "$term" "$@" ;;
        *)              clean "$term" -e "$@" ;;
    esac
}

# --- Étape 1 : lancé par Steam, on se relance dans un terminal ---------------
# (nécessaire pour saisir mot de passe et code de vérification Frontier)
if [[ ${1:-} != --in-terminal ]]; then
    if (($# == 0)); then
        echo "Usage (options de lancement Steam) : $SELF %command% [/edo]" >&2
        exit 2
    fi
    # Certains terminaux ne transmettent pas l'environnement de Steam/Proton :
    # on le passe par un fichier privé, supprimé dès sa lecture.
    env_file=$(mktemp "${XDG_RUNTIME_DIR:-/tmp}/ed-vr-launch.XXXXXX") || exit 1
    export -p >"$env_file"
    open_terminal "$SELF" --in-terminal "$env_file" "$@"
    status=$?
    if [[ -e $env_file ]]; then
        rm -f -- "$env_file"
        notify_error "Impossible d'ouvrir un terminal. Précisez-en un avec ED_TERMINAL."
        exit 1
    fi
    exit "$status"
fi

# --- Étape 2 : dans le terminal ----------------------------------------------
env_file=${2:?}
shift 2
steam_env=$(<"$env_file") || die "Environnement de Steam illisible."
rm -f -- "$env_file"

MINED_LAUNCHER=$(eval "$steam_env"; printf '%s' "${MINED_LAUNCHER:-}")
launcher=$(find_launcher "$@")
[[ -f $launcher ]] || die "MinEdLauncher introuvable : $launcher"
[[ -x $launcher ]] || die "MinEdLauncher n'est pas exécutable : chmod +x \"$launcher\""

# Les profils sont les fichiers .frontier-<nom>.cred de min-ed-launcher.
profiles=()
for file in "$CONFIG_DIR"/.frontier-*.cred; do
    [[ -f $file ]] || continue
    file=${file##*/.frontier-}
    profiles+=("${file%.cred}")
done

choice="" mode=""
choose "$STEAM_LABEL" "${profiles[@]}" "$NEW_LABEL" || exit 0
case $choice in
    "")             exit 0 ;;
    "$STEAM_LABEL") account=() ;;
    "$NEW_LABEL")   profile=$(ask_profile_name) || exit 0
                    account=(/frontier "$profile") ;;
    *)              account=(/frontier "$choice") ;;
esac

if [[ $mode == "${MODES[0]}" ]]; then display=/vr; else display=/novr; fi

# Restaure l'environnement de Steam (dont LD_LIBRARY_PATH) pour Proton.
term_type=${TERM:-xterm}
eval "$steam_env"
export TERM=$term_type

exec "$launcher" "$@" "${account[@]}" "$display" /autorun /autoquit waitForExit
