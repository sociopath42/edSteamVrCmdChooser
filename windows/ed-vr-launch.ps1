# Choisit le compte (CMDR) et l'affichage (VR ou écran), puis lance
# Elite Dangerous via min-ed-launcher.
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
$modes = @('VR', 'Écran')

# Erreur affichée dans la console, qui se fermerait sinon aussitôt.
function Stop-WithError([string]$Message) {
    Write-Host "ERREUR : $Message" -ForegroundColor Red
    [void](Read-Host 'Appuyez sur Entrée pour fermer')
    exit 1
}

# Menu texte : renvoie le libellé choisi, ou rien si annulation.
function Select-Text([string]$Prompt, [string[]]$Items) {
    Write-Host $Prompt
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

# Fenêtre à deux listes déroulantes : renvoie @{ Account; Mode }, ou rien si annulation.
function Show-LaunchForm([string[]]$Accounts) {
    Add-Type -AssemblyName System.Windows.Forms, System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Elite Dangerous'
    $form.Font = New-Object System.Drawing.Font('Segoe UI', 12)
    $form.ClientSize = New-Object System.Drawing.Size(440, 160)
    $form.FormBorderStyle = 'FixedDialog'
    $form.MaximizeBox = $false
    $form.MinimizeBox = $false
    $form.StartPosition = 'CenterScreen'
    $form.TopMost = $true

    $lists = @()
    $y = 16
    foreach ($row in @(@{ Label = 'Compte'; Items = $Accounts }, @{ Label = 'Affichage'; Items = $modes })) {
        $label = New-Object System.Windows.Forms.Label
        $label.Text = $row.Label
        $label.SetBounds(16, ($y + 4), 100, 28)
        $list = New-Object System.Windows.Forms.ComboBox
        $list.DropDownStyle = 'DropDownList'
        $list.SetBounds(120, $y, 304, 30)
        foreach ($item in $row.Items) { [void]$list.Items.Add($item) }
        $list.SelectedIndex = 0
        $form.Controls.Add($label)
        $form.Controls.Add($list)
        $lists += $list
        $y += 44
    }

    $ok = New-Object System.Windows.Forms.Button
    $ok.Text = 'Lancer'
    $ok.DialogResult = 'OK'
    $ok.SetBounds(208, 112, 104, 34)
    $cancel = New-Object System.Windows.Forms.Button
    $cancel.Text = 'Annuler'
    $cancel.DialogResult = 'Cancel'
    $cancel.SetBounds(320, 112, 104, 34)
    $form.Controls.Add($ok)
    $form.Controls.Add($cancel)
    $form.AcceptButton = $ok
    $form.CancelButton = $cancel

    try {
        if ($form.ShowDialog() -eq 'OK') {
            return @{ Account = [string]$lists[0].SelectedItem; Mode = [string]$lists[1].SelectedItem }
        }
    } finally {
        $form.Dispose()
    }
}

function Select-Launch([string[]]$Accounts) {
    try {
        return Show-LaunchForm $Accounts
    } catch {
        Write-Host "Fenêtre indisponible ($($_.Exception.Message)), menu texte :"
    }
    $account = Select-Text 'Quel compte utiliser ?' $Accounts
    if (-not $account) { return }
    $mode = Select-Text 'Quel affichage ?' $modes
    if (-not $mode) { return }
    return @{ Account = $account; Mode = $mode }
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

$selection = Select-Launch (@($steamLabel) + $profiles + @($newLabel))
if (-not $selection) { exit 0 }
$choice = $selection.Account

$account = @()
if ($choice -eq $newLabel) {
    $name = Read-ProfileName
    if (-not $name) { exit 0 }
    $account = @('/frontier', $name)
} elseif ($choice -ne $steamLabel) {
    $account = @('/frontier', $choice)
}

$display = if ($selection.Mode -eq $modes[0]) { '/vr' } else { '/novr' }
$allArgs = @($launchArgs) + $account + @($display, '/autorun', '/autoquit')
& $launcher @allArgs
exit $LASTEXITCODE
