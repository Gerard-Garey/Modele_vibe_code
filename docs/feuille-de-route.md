# Feuille de route

Tenue par `architect`, après chaque série de PR fusionnées. Chaque mise à jour est datée et cite le SHA de `main` et de la branche de travail.

## 1. Branche de travail en cours

- **Branche** : `claude/<nom>` — PR #<n> (brouillon)
- **Périmètre** (fermé) :
  - [ ] #<issue> — <titre> — agent : <coder…> — circuit : <1-4> — résultats : <aucun / lesquels>
- **Ordre des commits** : <les commits qui changent un résultat, dans l'ordre>
- **Revue finale complète** : <vérificateurs désignés>

## 2. Branches suivantes

| Branche | Issues | Motif du regroupement | Dépend de |
|---|---|---|---|

## 3. Issues hors plan

Issues ouvertes non rattachées à une branche, avec la raison.

## 4. Décisions du mainteneur

| N° | Date | Décision | Où elle est consignée |
|---|---|---|---|
| M1 | | | |

## 5. Escalades, relances et arrêts hors branche

Consultations faites hors de toute branche ouverte (`docs/agents/routage.md`, § 7) ; une consultation Fable compte pour la branche suivante.

| Date | Fiche / modèle / critère déclenché / statut obtenu / suite |
|---|---|

## 6. Versions

**Sans objet** (**À ADAPTER** : si le projet procède par versions, remplacer ce paragraphe par le tableau rempli). Tant que cette section est vide ou porte « sans objet », la revue de version ne s'applique pas (`docs/agents/revue-de-version.md`, ADR 0005).

| Version | Contenu exploitable | Branches (PR) | SHA de départ | État |
|---|---|---|---|---|

- **SHA de départ** : commit de fusion qui clôt la version précédente ; pour la première version, premier commit du projet, inclus. Il reste le même pour une nouvelle revue de la version.
- **État**, dans l'ordre (`en correction` seulement s'il y a un plan de correction) :
  - `en cours` ;
  - `achevée, revue à faire` : dernière branche de la version fusionnée ; la revue de version est la branche suivante (§ 2) ;
  - `en revue (PR #n)` ;
  - `en correction (revue : PR #n)` : plan de correction approuvé, ses branches au § 2, une nouvelle revue de version en dernier ; l'état revient ensuite à `achevée, revue à faire` ;
  - `revue faite (PR #n), close à la fusion` : écrit sur la branche de revue, avant sa fusion ;
  - `close (PR #n, <SHA de fusion>)` : SHA ajouté au point d'étape qui suit la fusion ; la version suivante peut être cadrée.
