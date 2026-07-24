# Azure Storage Account — scripts PowerShell

Scripts PowerShell pour créer, configurer et supprimer un compte de stockage Azure
(Standard v2), avec les bonnes pratiques de sécurité par défaut (TLS 1.2, accès blob
public désactivé).

## Prérequis

- Module Azure PowerShell (`Az`) installé :
  ```powershell
  Install-Module -Name Az -Repository PSGallery -Force
  ```
- Un abonnement Azure actif.

## Contenu

| Script | Rôle |
|---|---|
| `scripts/New-StorageAccount.ps1` | Crée un groupe de ressources (si besoin) + un compte de stockage StorageV2 avec la redondance de votre choix |
| `scripts/New-StorageAccount-DnsZone.ps1` | Variante avec points de terminaison de zone Azure DNS (fonctionnalité en préversion) |
| `scripts/Remove-StorageAccount.ps1` | Supprime un compte de stockage avec confirmation explicite |

## Utilisation

```powershell
# Se connecter à Azure
Connect-AzAccount

# Créer un compte de stockage RA-GRS (par défaut)
./scripts/New-StorageAccount.ps1 `
    -ResourceGroupName "rg-nextstep-demo" `
    -Location "francecentral" `
    -StorageAccountName "nextstepdemo01"

# Créer un compte avec une autre stratégie de redondance
./scripts/New-StorageAccount.ps1 `
    -ResourceGroupName "rg-nextstep-demo" `
    -Location "francecentral" `
    -StorageAccountName "nextstepdemo02" `
    -SkuName "Standard_GZRS"

# Supprimer un compte de stockage
./scripts/Remove-StorageAccount.ps1 `
    -StorageAccountName "nextstepdemo01" `
    -ResourceGroupName "rg-nextstep-demo"
```

## Types de comptes de stockage pris en charge

| Type | Redondance prise en charge | `kind` | Espace de noms hiérarchique |
|---|---|---|---|
| Usage général v2 standard | LRS / GRS / RA-GRS / ZRS / GZRS / RA-GZRS | `StorageV2` | Oui |
| Objets blob de blocs Premium | LRS / ZRS | `BlockBlobStorage` | Oui |
| Partages de fichiers Premium | LRS / ZRS | `FileStorage` | Non |
| Objets blob de pages Premium | LRS | `StorageV2` | Non |

## Notes de sécurité

- `AllowBlobPublicAccess $false` : empêche l'accès anonyme aux blobs par défaut.
- `MinimumTlsVersion TLS1_2` : impose TLS 1.2 pour toutes les connexions.
- La suppression d'un compte de stockage est **destructive** : toutes les données
  qu'il contient sont supprimées. Une récupération n'est pas garantie.

## Rappel : redondance

- **LRS** — 3 copies dans un seul datacenter (le moins cher, le moins résilient)
- **ZRS** — copies réparties sur plusieurs zones de disponibilité d'une même région
- **GRS** — copie asynchrone vers une région secondaire (lecture seule après bascule)
- **RA-GRS** — comme GRS, mais avec lecture continue de la région secondaire
- **GZRS / RA-GZRS** — combine ZRS (haute dispo locale) + GRS (protection régionale)
