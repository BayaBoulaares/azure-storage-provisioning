<#
.SYNOPSIS
    Supprime un compte de stockage Azure, avec confirmation explicite.

.DESCRIPTION
    ATTENTION : la suppression d'un compte de stockage supprime toutes les données
    qu'il contient (blobs, fichiers, files d'attente, tables). Cette action n'est
    pas garantie réversible. Sauvegardez vos données avant de continuer.

.PARAMETER StorageAccountName
    Nom du compte de stockage à supprimer.

.PARAMETER ResourceGroupName
    Nom du groupe de ressources contenant le compte.

.PARAMETER Force
    Ignore la confirmation interactive.

.EXAMPLE
    ./Remove-StorageAccount.ps1 -StorageAccountName "nextstepdemo01" -ResourceGroupName "rg-nextstep-demo"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$StorageAccountName,

    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [switch]$Force
)

$ErrorActionPreference = "Stop"

if (-not $Force) {
    $confirmation = Read-Host "Confirmez la suppression DÉFINITIVE de '$StorageAccountName' (toutes les données seront perdues). Tapez 'oui' pour continuer"
    if ($confirmation -ne "oui") {
        Write-Host "Suppression annulée." -ForegroundColor Yellow
        return
    }
}

Remove-AzStorageAccount -Name $StorageAccountName -ResourceGroupName $ResourceGroupName -Force

Write-Host "Compte de stockage '$StorageAccountName' supprimé." -ForegroundColor Green
