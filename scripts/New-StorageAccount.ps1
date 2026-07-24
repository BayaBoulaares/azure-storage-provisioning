<#
.SYNOPSIS
    Crée un compte de stockage Azure Standard v2 (RA-GRS) avec un groupe de ressources.

.DESCRIPTION
    Ce script :
    1. Se connecte à Azure (si nécessaire)
    2. Crée un groupe de ressources s'il n'existe pas déjà
    3. Crée un compte de stockage StorageV2 avec la redondance RA-GRS
    Options de sécurité par défaut : accès public aux blobs désactivé, TLS 1.2 minimum.

.PARAMETER ResourceGroupName
    Nom du groupe de ressources Azure.

.PARAMETER Location
    Région Azure (ex : westeurope, francecentral).

.PARAMETER StorageAccountName
    Nom du compte de stockage. Doit être unique globalement, 3-24 caractères, minuscules et chiffres uniquement.

.PARAMETER SkuName
    Stratégie de redondance. Valeurs possibles : Standard_LRS, Standard_GRS, Standard_RAGRS,
    Standard_ZRS, Standard_GZRS, Standard_RAGZRS. Défaut : Standard_RAGRS.

.EXAMPLE
    ./New-StorageAccount.ps1 -ResourceGroupName "rg-nextstep-demo" -Location "francecentral" -StorageAccountName "nextstepdemo01"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory = $true)]
    [string]$Location,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z0-9]{3,24}$')]
    [string]$StorageAccountName,

    [Parameter(Mandatory = $false)]
    [ValidateSet(
        "Standard_LRS", "Standard_GRS", "Standard_RAGRS",
        "Standard_ZRS", "Standard_GZRS", "Standard_RAGZRS"
    )]
    [string]$SkuName = "Standard_RAGRS"
)

$ErrorActionPreference = "Stop"

# 1. Vérifier la connexion Azure
$context = Get-AzContext
if (-not $context) {
    Write-Host "Aucune session Azure active. Connexion en cours..." -ForegroundColor Yellow
    Connect-AzAccount
}

# 2. Créer le groupe de ressources s'il n'existe pas
$rg = Get-AzResourceGroup -Name $ResourceGroupName -ErrorAction SilentlyContinue
if (-not $rg) {
    Write-Host "Création du groupe de ressources '$ResourceGroupName' dans '$Location'..." -ForegroundColor Cyan
    New-AzResourceGroup -Name $ResourceGroupName -Location $Location | Out-Null
}
else {
    Write-Host "Groupe de ressources '$ResourceGroupName' déjà existant." -ForegroundColor Gray
}

# 3. Vérifier la disponibilité du nom du compte de stockage
$availability = Get-AzStorageAccountNameAvailability -Name $StorageAccountName
if (-not $availability.NameAvailable) {
    throw "Le nom '$StorageAccountName' n'est pas disponible : $($availability.Message)"
}

# 4. Créer le compte de stockage
Write-Host "Création du compte de stockage '$StorageAccountName' (SKU: $SkuName)..." -ForegroundColor Cyan

$storageAccount = New-AzStorageAccount `
    -ResourceGroupName $ResourceGroupName `
    -Name $StorageAccountName `
    -Location $Location `
    -SkuName $SkuName `
    -Kind StorageV2 `
    -AllowBlobPublicAccess $false `
    -MinimumTlsVersion TLS1_2

Write-Host "`nCompte de stockage créé avec succès :" -ForegroundColor Green
$storageAccount | Format-List `
    StorageAccountName, Location, Sku, Kind, ProvisioningState

Write-Host "Points de terminaison primaires :" -ForegroundColor Green
$storageAccount.PrimaryEndpoints
