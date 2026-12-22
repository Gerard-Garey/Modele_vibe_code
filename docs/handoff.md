# Handoff — claude/revue-de-version (22 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `51ab2b7`, égale à `origin/claude/revue-de-version` ; batteries non lancées, le modèle n'en définit pas (`CLAUDE.md`, « Commandes », à adapter) ; CI « Contrôles du dépôt » `success` sur `51ab2b7`.

## 1. Suite prévue

La branche est terminée : il reste la fusion de la PR #13 par le mainteneur. Première action d'une session qui reprend : traiter avec lui les points de la rubrique 3.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Ce qui n'est écrit nulle part ailleurs :

- **La revue de version n'a jamais été exécutée** (mesuré : ce dépôt n'a ni code ni version). De tout le mécanisme, seul l'appel d'`audit` en effort `xhigh` a été sondé (ADR 0005, « Contexte ») ; Fable en `xhigh` n'a pas été essayé. Sa première exécution dans un projet réel vaudra calibration du seuil, du rythme des séances et du coût.
- **Étape de CI « Fichier de revue de version retiré »** (mesuré en local, pas sur GitHub) : extraite du YAML et lancée comme par GitHub Actions, elle rend 0, 1, 0 et 128 (message de `8bf15dd`). Sur GitHub elle ne s'exécute qu'à la sortie du brouillon : son premier passage réel est celui de la PR #13, à lire dans ses contrôles.
- **Deux contrôles de même nom sur un même commit** (supposé, non vérifié) : entre la sortie du brouillon et la création du second passage de CI, le contrôle vert du passage en brouillon reste affiché ; `audit` n'a pas pu établir lequel GitHub retient. D'où l'attente demandée à l'étape 5 de `docs/agents/handoff.md`.
- **`/code-review` tourne sur le modèle de la session** (mesuré au journal : `general-purpose`, `claude-fable-5-2`), alors que tous les agents de la branche ont été servis par Opus.
- **Accès GitHub en session cloud** (mesuré de nouveau) : `gh api` (REST) fonctionne ; les outils `mcp__github__*` sont absents, leur serveur ne s'étant pas connecté. L'issue B du handoff précédent reste d'actualité.
- **Préférence du mainteneur pour les entretiens** (mesuré, 5 puis 22 décembre 2026) : les questions du skill `grilling` se posent avec l'outil de questions, par tours de quatre au plus, et non en texte.

## 3. En attente du mainteneur

1. **Fusion de la PR #13**, par commit de fusion.
2. **Lectures de la session à confirmer** : l'ADR 0005 liste à part quinze choix de mise en œuvre (a à o) qui ne lui ont pas été soumis. Deux interprètent une de ses décisions :
   - *choix k* : les corrections de documentation de fond et d'ADR décidées en première séance attendent la fin de branche (règle 9) ; l'audit de version lit à leur place la décision notée dans le fichier. Lecture du point 12, « corriger, puis auditer » ;
   - *choix m* : un plan de correction refusé n'est reproposé que si la seconde séance ajoute des défauts.
3. **Limite sans règle** : beaucoup de décisions renversées, avec peu de défauts, chargent la branche de revue sans atteindre le seuil (ADR 0005, « Ce que l'ADR ne règle pas »). À revoir après la première revue réelle.
4. **Projets déjà créés depuis le modèle** : la règle ne les atteint pas ; leur alignement se fait à la main (ADR 0005, même section).
5. **Issue proposée, non créée** (libellés `documentation` et `needs-triage`) : **C — « claude: audit de version, mentionner le diff des règles du projet dans la fiche audit et le glossaire »**. `.claude/agents/audit.md` (« pas un diff ») et l'entrée « Audit de version » de `CONTEXT.md` ne disent pas que l'audit de version relit aussi le diff des corrections de l'étape 6 qui touchent les règles du projet ou `docs/exigences.md` (`docs/agents/revue-de-version.md`, étape 7). Effet faible : le brief désigne la procédure à l'agent. Dernier constat mineur d'`audit`, laissé sans correction par décision de la session.
6. **Points du handoff précédent** (`git show 52b9ad7:docs/handoff.md`, rubrique 3, points 2 à 7), que cette branche n'a pas traités : mesuré pour le point 6, les issues A et B ne figurant pas parmi les issues ouvertes ; supposé pour les autres.

## 4. Renvois

- PR #13 : objet, lignes d'escalade, contrôles ; bilan du journal des agents en commentaire.
- Décision : `docs/adr/0005-revue-de-version.md` ; annotations du 2026-12-22 des ADR 0001, 0002 et 0004.
- Règle : `CLAUDE.md`, « Sous-agents », paragraphe « Revue de version ». Étapes, rapports des relecteurs et trames : `docs/agents/revue-de-version.md`. Réglages : `docs/agents/routage.md` (§ 2, § 3, § 4.1, § 5.2, § 5.3, § 10).
- Glossaire : `CONTEXT.md`, de « Version » à « Plan de correction ». Déclaration des versions : `docs/feuille-de-route.md`, § 6.
- Commits de la branche : `git log --oneline main..HEAD`.

## 5. Skills, agents et workflows suggérés

- `mattpocock-skills:grilling`, pour trancher la rubrique 3 en entretien.
- `architect`, pour annoter l'ADR 0005 si le mainteneur change la lecture des choix k ou m.
- Workflow `circuit-technique`, pour l'issue C une fois créée.
- Dans un projet créé depuis le modèle : remplir la section « Versions » de la feuille de route, puis suivre `docs/agents/revue-de-version.md` à la première version achevée.
- `mattpocock-skills:writing-for-agents`, avant toute retouche de `CLAUDE.md` ou de la procédure.
