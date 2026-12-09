# Le Comptoir Laitier — chaîne ETL

Consolide les ventes du Comptoir Laitier (commandes en ligne et
livraisons aux crémiers), les enrichit avec le catalogue produits et le
référentiel des crémiers, puis les charge dans une base PostgreSQL.

## Entrées

| Source | Format | Contenu |
|---|---|---|
| Commandes en ligne | JSON | commandes passées sur le site |
| Livraisons aux crémiers | CSV | suivi des livraisons (équipe commerciale) |
| Catalogue produits | XML | références vendues |
| Référentiel des crémiers | CSV | clients professionnels |

## Sorties

- table `entrepot_vente` : une ligne par crémier et par référence.
  Clé primaire : `(code_cremier, reference)`.
- table `journal_rejet` : les lignes refusées, avec le motif et la ligne
  d'origine. Son identifiant `id_rejet` vient de la séquence
  `journal_rejet_id_rejet_seq`.

### Colonnes

`entrepot_vente`

| Colonne | Type |
|---|---|
| code_cremier | TEXT |
| reference | TEXT |
| montant_ttc | NUMERIC(12,2) |
| quantite | INTEGER |

`journal_rejet`

| Colonne | Type |
|---|---|
| id_rejet | BIGINT (séquence) |
| code_cremier | TEXT |
| date_livraison | DATE |
| reference | TEXT |
| prix_unitaire | NUMERIC(12,2) |
| quantite | INTEGER |
| motif_rejet | TEXT |
| ligne_origine | TEXT |

## Organisation du projet

```
infra/        base PostgreSQL (Docker) et schema.sql
metadata/     connexions et métadonnées Hop
pipelines/
├── ventes/        extraction, nettoyage et chargement
└── restitution/   états et exports
workflows/    orchestration de la chaîne
data/         fichiers sources, intermédiaires et rejets
```

## Prérequis

- Apache Hop
- Docker Desktop
- Git

## Installation

1. Démarrer la base : dans `infra/`, lancer `docker compose up -d`.
2. Créer les tables :

    Depuis la racine du projet.

    **Windows (PowerShell)**

    ```powershell
    docker cp infra/init/etat_base.sql sge-postgres:/tmp/init_base.sql
    docker exec -it sge-postgres psql -U hop -d projetETL -f /tmp/init_base.sql
    ```

    **Linux / macOS**

    ```bash
    docker exec -i sge-postgres psql -U hop -d projetETL < infra/init/init_base.sql
    ```

    **Attention** : le script supprime d'abord les tables existantes
    (`DROP TABLE IF EXISTS`). Ne le relancer que pour repartir d'une base vide.

3. Dans Hop, ouvrir le projet et vérifier la connexion à la base.

## Lancer la chaîne

Depuis le dossier d'installation de Hop, dans PowerShell :

    .\hop-run.bat --project=projet-etl --environment=projet-etl-dev --runconfig=local --file='${PROJECT_HOME}/workflows/chaine_automatisee.hwf'

dans un environnement Linux, remplacer '.\hop-run.bat' par 'hop-run'

Code de sortie : 0 en cas de succès, 1 en cas d'échec (lisible dans
`$LASTEXITCODE`).

## Décisions de traitement

- **Chargement rejouable** : insertion ou mise à jour sur la clé
  `(code_cremier, reference)`. Une relance ne crée ni doublon ni erreur.
- **Champs modifiables** : seuls les quantités et les prix sont mis à jour.
  `code_cremier` et `reference` ne changent jamais (clé naturelle).
- **Retours** : quand le statut des commandes web est `retournee`, le prix unitaire est
  passé en négatif, pour que le montant total des retours se soustraie.
- **Rejets** : les lignes refusées (prix manquants, commentaire "Chaîne du froid rompue" , etc.)
  ne bloquent pas la chaîne. Elles sont enregistrées dans `journal_rejet`
  avec leur motif et la ligne d'origine, pour être consultées ensuite.
- **Échecs** : un fichier source absent ou une base inaccessible
  interrompt la chaîne. Une ligne rejetée est seulement signalée.
