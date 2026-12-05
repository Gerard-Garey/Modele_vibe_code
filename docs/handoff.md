# Handoff — claude/handoff-fichier (5 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `c019203`, égale à `origin/claude/handoff-fichier` ; batteries non lancées, le modèle n'en définit pas (`CLAUDE.md`, « Commandes », à adapter) ; CI « Contrôles du dépôt » `success` sur `c019203`.

## 1. Suite prévue

La branche est terminée : il reste la fusion de la PR #10 par le mainteneur. Première action d'une session qui reprend : traiter avec lui les points de la rubrique 3.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Ce qui n'est écrit nulle part ailleurs :

- **Trois constats mineurs laissés sans correction**, par décision de la session (mesuré : rapports d'`audit` de la revue finale) : les étapes qui passent par GitHub ne citent aucune commande ; le script répond « Handoff a jour » pour une révision qui n'est pas la tête ; l'étape 3 de « Sortir du brouillon » ne voit pas des commits locaux non poussés. Ils sont repris dans les issues proposées de la rubrique 3.
- **Plugin `mattpocock-skills`** (mesuré) : son installation par le hook `SessionStart` a échoué au démarrage de cette session ; relancée à la main (`claude plugin install mattpocock-skills@claude-plugins-official`), elle a réussi, et les skills ont été disponibles en cours de session.
- **Accès GitHub en session cloud** (mesuré) : `gh api` (REST) fonctionne ; `gh pr`, `gh issue` et GraphQL sont refusés ; les outils `mcp__github__*` étaient absents de cette session. `docs/agents/issue-tracker.md` dit le contraire.
- **Préférence du mainteneur pour les entretiens** (mesuré, 5 décembre 2026) : les questions du skill `grilling` se posent avec l'outil de questions de Claude Code, par tours de quatre au plus, et non en texte.

## 3. En attente du mainteneur

1. **Fusion de la PR #10**, par commit de fusion.
2. **Annotation de l'ADR 0004 à confirmer** : une branche de travail dont la PR est sortie du brouillon sans être fusionnée reste la branche du handoff. Rédigée par `architect`, sans décision du mainteneur.
3. **Une branche ouverte sur instruction, sans issue, est-elle une « branche de travail »** au sens de `CONTEXT.md` ? Celle-ci a été traitée comme telle. La définition du glossaire parle d'un périmètre fermé d'issues.
4. **Travail non commitable en session cloud** (en attente de visa) : il disparaît avec le conteneur. `docs/agents/handoff.md` demande seulement de dire comment le refaire ; où le conserver reste à décider.
5. **Skill `claude-handoff` du plugin** : il écrit lui aussi en répertoire temporaire, et l'ADR 0004 (point 13) ne nomme que `/handoff`. La règle doit-elle le viser ?
6. **Issues proposées, non créées** (libellés `enhancement` et `needs-triage` pour A, `bug` et `needs-triage` pour B) :
   - **A — « claude: tests et contrôles complémentaires de controle_handoff.sh »**. Aucun test du script n'est versionné, alors que son défaut le plus grave est un faux statut 0. À y joindre : comparer `HEAD` à `origin/<branche>`, changer le libellé quand la révision contrôlée n'est pas la tête, et décider si le script doit lire la nature « fin de branche » et la tête citée dans l'en-tête du handoff.
   - **B — « docs: issue-tracker.md, voies d'accès GitHub en session cloud »**. Le document dit `gh` absent en session cloud (voir la rubrique 2) et ne couvre pas les opérations sur les PR : état de la CI, corps de la PR, sortie du brouillon. À rapprocher de l'issue #4.
7. **Projets déjà créés depuis le modèle** : la règle ne les atteint pas ; leur alignement se fait à la main, hors de ce dépôt (ADR 0004, « Ce que l'ADR ne règle pas »).

## 4. Renvois

- PR #10 : objet, circuit d'agents et lignes d'escalade ; bilan du journal des agents en commentaire 7436434765.
- Décision : `docs/adr/0004-handoff-en-fichier.md`. Règle : `CLAUDE.md`, « Git et GitHub », puce « Handoff dans `docs/handoff.md` ». Étapes et trame : `docs/agents/handoff.md`. Contrôle : `.claude/outils/controle_handoff.sh`.
- Commits de la branche : `git log --oneline main..HEAD`. Le script et ses mesures : message de `689d7e0`.

## 5. Skills, agents et workflows suggérés

- `mattpocock-skills:grilling`, pour trancher la rubrique 3 en entretien.
- `architect`, pour les points 2 et 3 (ADR, glossaire).
- Workflow `circuit-technique` (`coder`, puis `audit`), pour l'issue A une fois créée.
- `mattpocock-skills:writing-for-agents`, avant toute retouche de `CLAUDE.md`.
