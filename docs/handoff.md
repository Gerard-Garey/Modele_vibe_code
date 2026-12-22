# Handoff — claude/revue-de-version (22 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `07112d2`, égale à `origin/claude/revue-de-version` ; batteries non lancées, le modèle n'en définit pas (`CLAUDE.md`, « Commandes », à adapter) ; CI « Contrôles du dépôt » `success` sur `07112d2`. La PR #13 est sortie du brouillon.

## 1. Suite prévue

La branche est terminée : il reste la fusion de la PR #13 par le mainteneur, puis l'envoi par lui, aux sessions des dépôts créés depuis le modèle, du prompt d'alignement que la session lui a remis. Première action d'une session qui reprend ici : traiter avec lui les points de la rubrique 3.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Ce qui n'est écrit nulle part ailleurs :

- **La revue de version n'a jamais été exécutée** (mesuré : ce dépôt n'a ni code ni version). De tout le mécanisme, seul l'appel d'`audit` en effort `xhigh` a été sondé (ADR 0005, « Contexte ») ; Fable en `xhigh` n'a pas été essayé. Sa première exécution dans un projet réel vaudra calibration des deux seuils, du rythme des séances et du coût.
- **Prompt d'alignement des dépôts dérivés** (mesuré) : remis au mainteneur dans la conversation du 22 décembre 2026, il n'est pas versionné. Il s'appuie sur le commit de fusion de la PR #13 : il ne s'envoie qu'après cette fusion. Les commandes qu'il cite pour lire le dépôt modèle public ont été essayées sur la PR #12 (`git fetch` par URL vers une référence temporaire, repérage du commit de fusion, `git show`) ; le diff public d'une PR (`…/pull/13.diff`) n'était pas joignable depuis cette session cloud, son hôte étant refusé par le proxy.
- **Deux contrôles de même nom sur un même commit** (supposé, non vérifié) : entre la sortie du brouillon et la création du second passage de CI, le contrôle vert du passage en brouillon reste affiché ; `audit` n'a pas pu établir lequel GitHub retient. D'où l'attente demandée à l'étape 5 de `docs/agents/handoff.md`.
- **`/code-review` tourne sur le modèle de la session** (mesuré au journal : `general-purpose`, `claude-fable-5-2`), alors que tous les agents de la branche ont été servis par Opus.
- **Accès GitHub en session cloud** (mesuré de nouveau) : `gh api` (REST) fonctionne ; les outils `mcp__github__*` sont absents, leur serveur ne s'étant pas connecté. L'issue B du handoff précédent reste d'actualité.
- **Préférence du mainteneur pour les entretiens** (mesuré, 5 puis 22 décembre 2026) : les questions du skill `grilling` se posent avec l'outil de questions, par tours de quatre au plus, et non en texte.

## 3. En attente du mainteneur

1. **Fusion de la PR #13**, par commit de fusion.
2. **Une extension non tranchée** (ADR 0005, choix o) : un plan de correction décidé dès la première séance *après l'alerte* suspend l'audit de version comme après le seuil (point 19, qui ne parlait que du seuil).
3. **Choix de mise en œuvre de la session** : l'ADR 0005 en liste quinze (a à o) qui ne lui ont pas été soumis ; ils se modifient sans rouvrir ses vingt-six décisions.
4. **Issue proposée, non créée** (libellés `documentation` et `needs-triage`) : **D — « docs: revue de version, ne pas alerter après un plan refusé si la seconde séance n'ajoute rien »**. `docs/agents/revue-de-version.md`, « Seuil » : après un plan refusé en première séance (point 25), l'alerte repart à la seconde même si elle n'ajoute aucune correction, la phrase « s'il refuse, elle n'y revient que… » ne visant que le refus d'une alerte. Effet : une question de trop. Correction : « s'il refuse, ou s'il a déjà refusé le plan proposé au seuil, … », et le choix o de l'ADR à aligner. Dernier constat mineur d'`audit`, laissé sans correction par décision de la session.
5. **Projets déjà créés depuis le modèle** : alignés par le prompt de la rubrique 1, dépôt par dépôt ; la section « Versions » que chaque session y écrira est à confirmer.
6. **Points du handoff précédent** (`git show 52b9ad7:docs/handoff.md`, rubrique 3, points 2 à 7), que cette branche n'a pas traités : mesuré pour le point 6, les issues A et B ne figurant pas parmi les issues ouvertes ; supposé pour les autres.

## 4. Renvois

- PR #13 : objet, lignes d'escalade, contrôles ; bilan du journal des agents en commentaire.
- Décision : `docs/adr/0005-revue-de-version.md` (vingt-six points) ; annotations du 2026-12-22 des ADR 0001, 0002 et 0004.
- Règle : `CLAUDE.md`, « Sous-agents », paragraphe « Revue de version ». Étapes, rapports des relecteurs, seuil, alerte et trames : `docs/agents/revue-de-version.md`. Réglages : `docs/agents/routage.md` (§ 2, § 3, § 4.1, § 5.2, § 5.3, § 10).
- Glossaire : `CONTEXT.md`, de « Version » à « Plan de correction ». Déclaration des versions : `docs/feuille-de-route.md`, § 6.
- Commits de la branche : `git log --oneline main..HEAD`.

## 5. Skills, agents et workflows suggérés

- `mattpocock-skills:grilling`, pour trancher la rubrique 3 en entretien.
- `architect`, pour annoter l'ADR 0005 si le mainteneur tranche le point 2 ou change un choix de mise en œuvre.
- Workflow `circuit-technique`, pour l'issue D une fois créée.
- Dans un projet créé depuis le modèle : le prompt d'alignement, puis `docs/agents/revue-de-version.md` à la première version achevée.
- `mattpocock-skills:writing-for-agents`, avant toute retouche de `CLAUDE.md` ou de la procédure.
