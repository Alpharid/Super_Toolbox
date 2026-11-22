# Ouvre un onglet Windows Terminal (fenêtre « Chantiers ») dédié à UN chantier sous Antigravity (agy).
# Pendant Antigravity de chantier.ps1 (Claude) — ne touche pas à chantier.ps1.
# Usage :
#   powershell -ExecutionPolicy Bypass -File D:\Super_Toolbox\scripts\chantiers\chantier_agy.ps1 -Nom mon-chantier [-Racine C:\MonProjet] [-Model gemini-4-neon-high] [-Effort high] [-Auto]
# Modèles courants (voir `agy models`) :
#   - conception / architecture complexe : gemini-4-neon-high (ou gemini-4-neon-xhigh)
#   - dev standard / équilibré           : gemini-4-carbon-medium (ou gemini-4-neon-medium)
#   - tâches mécaniques / docs / sync    : gemini-4-argon-medium (ou gemini-3.8-flash-medium)
param(
    [Parameter(Mandatory = $true)][string]$Nom,
    [string]$Racine = (Get-Location).Path,
    [string]$Fiches = "docs\chantiers",
    [string]$Model = "gemini-4-neon-high",
    [ValidateSet("low", "medium", "high", "xhigh", "max")][string]$Effort = "high",
    [switch]$Auto,
    [switch]$Session
)

$fiche = Join-Path $Racine (Join-Path $Fiches "$Nom.md")
if (-not (Test-Path $fiche)) { Write-Error "Pas de fiche : $fiche"; exit 1 }

if ($Session) {
    Set-Location $Racine
    $rel = ($Fiches -replace '\\', '/') + "/$Nom.md"
    $consigne = "Chantier $Nom. Lis HANDOVER.md puis $rel et fais ce qu'elle demande, rien d'autre. " +
        "Mets la fiche a jour au fil de l'eau (etat en tete). " +
        "Si une decision du proprietaire manque, fais une page de decision sombre (pre-cochee avec tes recommandations, champ commentaire par question, champ libre en fin, bouton Copier verifie par node --check), ouvre-la dans Opera GX et continue tout ce qui n'en depend pas. " +
        "Commite uniquement tes fichiers (identite Alpharid <67369311+Alpharid@users.noreply.github.com>), ne pousse pas sans consigne explicite de la fiche. " +
        "Quand le chantier est fini, passe l'etat en FINI et resume en quelques lignes."

    $agyArgs = @('--model', $Model, '--effort', $Effort)
    if ($Auto) { $agyArgs += @('--dangerously-skip-permissions') }
    $agyArgs += @('-i', $consigne)
    & agy @agyArgs
    exit
}

$args2 = @(
    '-NoExit', '-ExecutionPolicy', 'Bypass', '-File', $PSCommandPath,
    '-Nom', $Nom, '-Racine', $Racine, '-Fiches', $Fiches,
    '-Model', $Model, '-Effort', $Effort, '-Session'
)
if ($Auto) { $args2 += '-Auto' }

wt -w Chantiers nt -d $Racine --title "$(Split-Path -Leaf $Racine) : $Nom [$Model]" powershell @args2
