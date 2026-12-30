# Choisit le compte (CMDR) puis lance Elite Dangerous en VR via min-ed-launcher.
# https://github.com/rfvgyhn/min-ed-launcher
#
# Options de lancement Steam (script placé dans le dossier du jeu) :
#   cmd /c "powershell -NoProfile -ExecutionPolicy Bypass -File ed-vr-launch.ps1 %command% /edo"
#
# Variable facultative : MINED_LAUNCHER = chemin de MinEdLauncher.exe
#
# Garder ce fichier en UTF-8 avec BOM, sinon PowerShell 5.1 abîme les accents.

$ErrorActionPreference = 'Stop'
$launchArgs = $args
$steamLabel = 'Compte Steam'
$newLabel = '+ Ajouter un compte Frontier'

# Erreur affichée dans la console, qui se fermerait sinon aussitôt.
function Stop-WithError([string]$Message) {
    Write-Host "ERREUR : $Message" -ForegroundColor Red
    [void](Read-Host 'Appuyez sur Entrée pour fermer')
    exit 1
}

# Renvoie le libellé choisi, ou rien si annulation.
function Select-Account([string[]]$Items) {
    $prompt = 'Quel compte utiliser ?'
    try {
        return $Items | Out-GridView -Title "Elite Dangerous VR - $prompt" -OutputMode Single
    } catch {
        # Out-GridView absent de cette installation : menu texte
        Write-Host $prompt
        for ($i = 0; $i -lt $Items.Count; $i++) { Write-Host "$($i + 1)) $($Items[$i])" }
        while ($true) {
            $answer = Read-Host 'Numéro (vide pour annuler)'
            if (-not $answer) { return }
            $number = 0
            if ([int]::TryParse($answer, [ref]$number) -and $number -ge 1 -and $number -le $Items.Count) {
                return $Items[$number - 1]
            }
            Write-Host 'Choix invalide.'
        }
    }
}

function Read-ProfileName {
    while ($true) {
        $name = Read-Host 'Nom du nouveau profil (lettres, chiffres, - et _ ; vide pour annuler)'
        if (-not $name) { return }
        # min-ed-launcher enregistre les profils en minuscules
        $name = $name.ToLowerInvariant()
        if ($name -cmatch '^[a-z0-9][a-z0-9_-]*$') { return $name }
        Write-Host 'Nom invalide.'
    }
}

function Find-Launcher {
    if ($env:MINED_LAUNCHER) { return $env:MINED_LAUNCHER }
    foreach ($arg in $launchArgs) {
        if ($arg -match '[\\/]EDLaunch\.exe$') {
            $path = Join-Path (Split-Path -Parent $arg) 'MinEdLauncher.exe'
            if (Test-Path -LiteralPath $path) { return $path }
        }
    }
    return Join-Path $PSScriptRoot 'MinEdLauncher.exe'
}

if ($launchArgs.Count -eq 0) {
    Stop-WithError 'Ce script se lance depuis les options de lancement Steam (voir README).'
}

$launcher = Find-Launcher
if (-not (Test-Path -LiteralPath $launcher -PathType Leaf)) {
    Stop-WithError "MinEdLauncher.exe introuvable : $launcher"
}

# Les profils sont les fichiers .frontier-<nom>.cred de min-ed-launcher.
$configDir = Join-Path $env:LOCALAPPDATA 'min-ed-launcher'
$profiles = @()
if (Test-Path -LiteralPath $configDir) {
    $profiles = @(Get-ChildItem -LiteralPath $configDir -File -Force |
        Where-Object { $_.Name -match '^\.frontier-.+\.cred$' } |
        ForEach-Object { $_.Name -replace '^\.frontier-' -replace '\.cred$' })
}

$choice = Select-Account (@($steamLabel) + $profiles + @($newLabel))
if (-not $choice) { exit 0 }

$account = @()
if ($choice -eq $newLabel) {
    $name = Read-ProfileName
    if (-not $name) { exit 0 }
    $account = @('/frontier', $name)
} elseif ($choice -ne $steamLabel) {
    $account = @('/frontier', $choice)
}

$allArgs = @($launchArgs) + $account + @('/vr', '/autorun', '/autoquit')
& $launcher @allArgs
exit $LASTEXITCODE
