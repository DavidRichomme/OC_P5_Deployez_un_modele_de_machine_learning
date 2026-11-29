# PROJET Futurisys (Prédiction des démissions)

Projet de mise en ligne d'un modèle IA permettant la prédiction des futures démissions au sein d'une ESN.
Il s'agit d'une API (FastAPI) qui expose le modèle (régression logistique, seuil 0.3), enregistre les entrées et les prédictions dans PostgreSQL, avec tests et déploiement automatisés.

Réalisé dans le cadre de la formation OpenClassrooms : AI Engineer

## Stack technique

- **Backend** : Python 3.12 et uv, FastAPI
- **Machine learning** : scikit-learn, joblib
- **Validation des données** : Pydantic
- **ORM / Base de données** : SQLAlchemy, PostgreSQL, SQLite (tests uniquement)
- **Environnement** : Docker, Docker Compose,  GitHub
- **CI-CD** : GitHub Actions, avec les images publiées dans GHCR (GitHub Container Registry)
- **Tests** : Pytest , pytest-cov

## Architecture

Le projet suit une architecture en couches de façon a cloisonner les différentes parties du code:

![Schéma de l'architecture logicielle](Documentation/ArchitectureCouches.png)

- `db/` : accès à la base : database.py (connexion), models.py (modèles SQLAlchemy), crud.py (lecture et écriture), create_db.py et seed.py (création et remplissage)
- `services/` : le service charge le modèle et calcule la prédiction.
- `routers/` : endpoints de FastAPI
- `Models/` : le modèle IA sauvegardé 
- `tests/` : tests de l'API et de service et un fichier commun de configuration
- `main.py`  : application FastAPI
- `config.py` : configuration (seuil, chemin du modèle, clé d'API)
- `dependencies.py` :  base de données et clé d'API
- `schemas.py`: validation Pydantic
- `train.py` : Entrainnement du modele qui produit le fichier .joblib dans le dossier Models/


## Routes de l'API

- **/predict** : Calcule une prédiction et l'enregistre en base
- **/predictions** : Liste les prédictions enregistrées
- **/predictions/{id}** : Détail d'une prédiction
- **/health** : Vérifie que l'API fonctionne

## Installation

### Prérequis

- Python 3.12
- [uv](https://docs.astral.sh/uv/) (gestionnaire de dépendances)
- Docker et Docker Compose


### 1. Cloner le dépôt

```bash
git clone https://github.com/davidrichomme/OC_P5_Deployez_un_modele_de_machine_learning.git
cd OC_P5_Deployez_un_modele_de_machine_learning
```

### 2. Configurer les variables d'environnement

Créer un fichier .env, puis renseigner les valeurs :

```bash
touch .env
```

| Variable | Rôle |
|---|---|
| `API_KEY` | Clé secrète exigée dans l'en-tête `X-API-Key` |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Identifiants de la base |
| `POSTGRES_HOST`, `POSTGRES_PORT` | Adresse de la base (`localhost` et `5433` en local) |

Le fichier `.env` d'origine n'est jamais versionné.

### 3a. Avec Docker (API et base ensemble)

```bash
docker compose up --build
```

### 3b. Sans Docker pour l'API (base PostgreSQL dans Docker)

1. Démarrer uniquement PostgreSQL : `docker compose up -d db`
2. Installer les dépendances : `uv sync`
3. Lancer l'API :
   ```bash
   uv run uvicorn src.main:app --reload
   ```

### 4. Créer les tables et charger le dataset

```bash
uv run python -m src.db.create_db
uv run python -m src.db.seed
```

### 5. Vérifier

- API : `http://localhost:8000` **(ou 8001 si le port 8000 est occupé)**
- Documentation Swagger : `http://localhost:8000/docs`
- Test rapide : `http://localhost:8000/health` doit renvoyer `{"status": "ok"}`


## Utilisation

La documentation interactive (Swagger) est disponible sur `http://localhost:8000/docs`.

### Routes

| Méthode | Route | Authentification nécessaire
|---|---|---|---|
| GET | `/health` | Non |
| POST | `/predict` | Oui |
| GET | `/predictions` | Oui |
| GET | `/predictions/{prediction_id}` | Oui |

Les routes protégées exigent l'en-tête `X-API-Key` avec la clé définie dans `.env`.

### Exemple d'appel

Exemple de payload envoyée a l'api

```bash
curl -X 'POST' \
  'http://localhost:8001/predict' \
  -H 'accept: */*' \
  -H 'X-API-Key: votre_cle_api' \
  -H 'Content-Type: application/json' \
  -d '{
  "annee_experience_totale": 1.9459101490553132,
  "annees_dans_l_entreprise": 1.0986122886681098,
  "annees_dans_le_poste_actuel": 0,
  "annees_depuis_la_derniere_promotion": 1.0986122886681098,
  "augmentation_salaire_precedente": 16,
  "departement_consulting": 1,
  "departement_ressources_humaines": 0,
  "distance_domicile_travail": 1,
  "fe1_tranche_salariale": 1,
  "fe2_satisfaction_globale": 12,
  "fe3_tranche_age": 1,
  "frequence_deplacement": 1,
  "genre": 0,
  "heure_supplementaires": 1,
  "niveau_education": 3,
  "nombre_experiences_precedentes": 1.0986122886681098,
  "note_evaluation_actuelle": 1.3862943611198906,
  "note_evaluation_precedente": 3,
  "poste": 0.1986,
  "statut_marital_divorce": 0,
  "statut_marital_marie": 1
}'
```

Réponse de l'api :

```json
{
  "id": 12,
  "probabilite": 0.6025409556091471,
  "classe_predite": 1
}
```
`id` identifiant unique pour chaque nouvelle prédiction 
`probabilite` valeur comprise entre 0 et 1 permettant de définir (selon la valeur du seuil) la classe_predite
`classe_predite` vaut 1 (risque de départ) si la probabilité est supérieure ou égale au seuil de 0.3, sinon 0.

### Format des entrées

Les 21 champs sont obligatoires et aucun champ supplémentaire n'est accepté. Les valeurs doivent être **déjà transformées**, comme dans le jeu de données d'entraînement (logarithme pour cinq colonnes, poste encodé, colonnes 0/1). Les bornes et les descriptions de chaque champ sont détaillées dans Swagger.

### Codes de réponse

| Code | Signification |
|---|---|
| 200 | Succès |
| 401 | Clé d'API absente ou invalide |
| 404 | Prédiction introuvable |
| 422 | Données invalides (valeur hors bornes, champ manquant ou inconnu) |


## Authentification et sécurisation

### Authentification

L'API est protégée par une **clé d'API unique** :

- la clé est définie dans la variable d'environnement `API_KEY` ;
- le client l'envoie dans l'en-tête `X-API-Key` à chaque requête ;
- sans clé ou avec une clé invalide, l'API répond **401** ;
- seule la route `/health` est publique (elle sert à vérifier que le service est en ligne).

### Gestion des secrets

- Les secrets (`API_KEY`, mot de passe PostgreSQL) sont lus dans des **variables d'environnement**, jamais écrits dans le code.
- Les fichiers `.env` et `.env.prod` sont exclus de Git (`.gitignore`).
- En CI/CD, les secrets sont stockés dans les **secrets GitHub**, séparés par environnement (Dev et Prod). Chaque environnement a sa propre base, son propre utilisateur et son propre mot de passe.
- Les tests utilisent des valeurs factices : aucune vraie clé n'est exposée dans les journaux de la CI.

### Autres bonnes pratiques

- **Validation stricte des entrées** (Pydantic) : types, bornes, champs inconnus refusés (422).
- **Aucune donnée personnelle directe** dans les payload d'entrée et le dataset (pas de nom ni d'identifiant d'employé).


## Base de données

La base **PostgreSQL** stocke le jeu de données d'origine, les entrées envoyées à l'API et les prédictions du modèle dans trois tables séprarées

### Schéma

![Schéma de la base de données](Documentation/SchemaBDD.png)

| Table | Rôle |
|---|---|
| `dataset` | Jeu de données d'origine (1470 lignes : 21 variables et la cible `a_quitte_l_entreprise`). Table autonome, sans relation avec les autres. |
| `inputs` | Une ligne par appel à `/predict` : les 21 valeurs de la paylaod. |
| `predictions` | Le résultat du modèle (`classe_predite`, `probabilite`) et la date. Liée à `inputs` par `input_id`. |

Relation : **`inputs` 1-1 `predictions`** (chaque entrée a exactement une prédiction).

### Création et chargement

- Les tables sont créées avec SQLAlchemy par `src/db/create_db.py`.
- Un script SQL équivalent est fourni : `Documentation/CreateDBScript.sql`.
- Le jeu de données original est chargé par `src/db/seed.py`.

### Stockage et gestion des données

1. L'utilisateur envoie une requête `POST /predict`.
2. Les données sont validées par Pydantic (types, bornes, champs inconnus refusés).
3. Le modèle calcule la probabilité et la classe.
4. La fonction `log_interaction` (`src/db/crud.py`) enregistre l'entrée dans `inputs` et le résultat dans `predictions`, dans la même opération.
5. Les prédictions sont relisibles via `GET /predictions` et `GET /predictions/{id}`.

Chaque appel valide est donc tracé : c'est l'historique des interactions entre les utilisateurs et le modèle.

### Exemples et requêtes

- Exemples d'entrées et de sorties : `Documentation/exemples_entrees_sorties.csv`.
- Requêtes de lecture et d'interrogation : `Documentation/requetes_exploitation.sql`(nombre de lignes, dernières prédictions, répartition des classes, probabilité moyenne, jointure entrées/prédictions).

### Besoins analytiques

Les données enregistrées permettent de suivre :

- le **volume d'utilisation** (nombre de prédictions dans le temps) ;
- la **répartition des classes prédites** et la probabilité moyenne ;

Un tableau de bord pourrait s'alimenter directement avec les requêtes SQL ci-dessus.


## Tests

Les tests utilisent **Pytest**, avec une base **SQLite en mémoire** à la place de PostgreSQL : la vraie base n'est jamais touchée et la CI n'a pas besoin de PostgreSQL. Chaque test part d'une base vide.

```bash
uv run pytest -v --cov=src
```

| Domaine | Cas couverts |
|---|---|
| Disponibilité | `/health` renvoie 200 |
| Authentification | clé invalide, clé vide, clé absente : 401 |
| Prédiction | entrée valide : 200, probabilité entre 0 et 1, classe-predite 0 ou 1 |
| Validation | valeur hors bornes et champ inconnu : 422 |
| Lecture | liste vide, liste après un POST, détail d'une prédiction, id inexistant : 404 |
| Intégrité des données | un appel valide crée une ligne dans `inputs` et une dans `predictions` |
| Service | `predire()` renvoie une probabilité et une classe valides |

**Couverture : 73 %** (13 tests). Tout le code de l'API est couvert (routes, services, schémas, accès aux données). Les 27 % restants correspondent aux scripts lancés à la main (`create_db.py`, `seed.py`, `train.py`) et à `get_db`, remplacé par la base de test.

Les tests sont exécutés automatiquement à chaque pull request et à chaque push (voir ci-dessous).

## Déploiement et CI/CD

### Organisation du dépôt

- Branches : `main` (production), `develop` (intégration) et `feature/*` (une branche par fonctionnalité).
- Les versions sont marquées par des **tags** (`v0.1.0` à `v1.0.0`).

### Pipeline GitHub Actions (`.github/workflows/ci-cd.yml`)

| Étape | Déclenchement | Action |
|---|---|---|
| `test` | pull request vers `develop`, push sur `develop` ou `main` | installe les dépendances et lance Pytest avec la couverture |
| `build` | après `test` | construit l'image Docker |
| `deploy-dev` | push sur `develop` | publie l'image `:dev` dans GHCR (environnement GitHub **Dev**) |
| `deploy-prod` | push sur `main` | publie l'image `:prod` dans GHCR (environnement GitHub **Prod**) |

Si les tests échouent, l'image n'est ni construite ni publiée.

### Environnements et secrets

Deux environnements (Dev et Prod) avec chacun sa base, son utilisateur et ses secrets GitHub. Aucun secret n'est écrit dans le code ou le fichier YAML.

### Images publiées

Les images Docker sont publiées dans le registre GitHub (GHCR) sous le nom `ghcr.io/davidrichomme/api-projet-5-oc`, avec l'étiquette `:dev` (branche `develop`) ou `:prod` (branche `main`). En local, l'application se lance avec `docker compose up --build` (voir Installation).

### Hébergement

L'image est publiée dans le registre GitHub (GHCR) et peut être déployée sur tout hébergeur compatible Docker. Hugging Face n'a pas été utilisé : l'hébergement gratuit n'était plus disponible.


## Documentation

- **API** : la documentation interactive (Swagger) est disponible sur `http://localhost:8000/docs` une fois l'API lancée.
- **Modèle** : les données, le choix du modèle, ses performances et son protocole de mise à jour sont décrits dans [la documentation technique du modèle](Documentation/modele.md).


## Auteur

David Richomme — [Github](https://github.com/DavidRichomme)
