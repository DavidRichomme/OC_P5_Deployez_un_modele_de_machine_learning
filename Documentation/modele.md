# Documentation technique du modèle

## Objectif
Prédire si un employé risque de quitter l'entreprise (classification binaire, cible `a_quitte_l_entreprise`).

## Données
- 1470 lignes, 21 variables d'entrée, sans valeur manquante.
- Certaines variables sont transformées avant d'entrer dans le modèle : cinq colonnes en log1p (`nombre_experiences_precedentes`, `annee_experience_totale`, `annees_dans_l_entreprise`, `annees_depuis_la_derniere_promotion`, `note_evaluation_actuelle`), le poste encodé en numérique, les catégories en colonnes 0/1.
- L'API attend donc les valeurs **déjà transformées** (voir l'exemple dans Swagger).
- Séparation entraînement/test : 80/20, stratifiée, `random_state=42`.

## Modèle retenu
- Pipeline scikit-learn : `MinMaxScaler` sur 19 colonnes, puis `LogisticRegression` (C=0.1, class_weight balanced, max_iter=1000).
- Comparée à un modèle de référence (Dummy) et à XGBoost, la regression logisitique présentait de meilleurs résultats, en particulier sur le rappel 
- Seuil de décision : 0.3 (la classe 1 est prédite si la probabilité est ≥ 0.3).
- Fichier : `Models/model_reg_log.joblib`.

## Performances (classe « départ »)
| Métrique | Valeur |
|---|---|
| Précision | 0.213 |
| Rappel | 0.894 |
| F1 | 0.344 |

Le seuil bas favorise le rappel : on détecte presque tous les départs, en revanche on détecte egalement de nombreuses fausses alertes.

## Limites
- Petit jeu de données, classes déséquilibrées.
- Précision faible : le modèle est une aide à la décision, pas un verdict.

## Maintenance
1. Réentraîner avec `src/train.py` quand de nouvelles données sont disponibles.
2. Comparer les nouvelles métriques aux valeurs ci-dessus.
3. Si elles sont meilleures, remplacer le fichier `.joblib`, lancer les tests, puis créer un nouveau tag de version.