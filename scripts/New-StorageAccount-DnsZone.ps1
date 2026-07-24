<#
.SYNOPSIS
    Crée un compte de stockage Azure avec des points de terminaison de zone Azure DNS (préversion).

.DESCRIPTION
    Nécessite d'être inscrit à la préversion "Points de terminaison de zone Azure DNS"
    et d'avoir installé Az.Storage version 4.4.2-preview ou ultérieure :

        Install-Module PowerShellGet -Repository PSGallery -Force
        # Fermer / rouvrir PowerShell
        Install-Module Az.Storage -Repository PsGallery -RequiredVersion 4.4.2-preview -AllowClobber -AllowPrerelease -Force

.PARAMETER ResourceGroupName
    Nom du groupe de ressources Azure (doit déjà exister).

.PARAMETER Location
    Région Azure.

.PARAMETER StorageAccountName
    Nom du compte de stockage, unique globalement.

.EXAMPLE
    ./New-StorageAccount-DnsZone.ps1 -ResourceGroupName "rg-nextstep-demo" -Location "francecentral" -StorageAccountName "nextstepdnszone01"
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$ResourceGroupName,

    [Parameter(Mandatory = $true)]
    [string]$Location,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-z0-9]{3,24}$')]
    [string]$StorageAccountName
)

$ErrorActionPreference = "Stop"

$account = New-AzStorageAccount `
    -ResourceGroupName $ResourceGroupName `
    -Name $StorageAccountName `
    -SkuName Standard_RAGRS `
    -Location $Location `
    -Kind StorageV2 `
    -AllowBlobPublicAccess $false `
    -MinimumTlsVersion TLS1_2 `
    -DnsEndpointType AzureDnsZone

Write-Host "Points de terminaison primaires :" -ForegroundColor Green
$account.PrimaryEndpoints

Write-Host "Points de terminaison secondaires :" -ForegroundColor Green
$account.SecondaryEndpoints
