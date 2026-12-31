# Handoff — claude/inspiring-fermat-p1lpva (31 décembre 2026, fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `2c37833` ; batteries non lancées, le modèle n'en définit pas (`CLAUDE.md`, « Commandes », à adapter) ; CI « Contrôles du dépôt » `success` sur `2c37833`, « Compilation LaTeX » (non requise) `success` sur `c2fa6a0`, en cours sur `2c37833` à la rédaction.

## 1. Suite prévue

La branche règle les cinq issues ouvertes (#4, #5, #6, #8, #9) : il reste la fusion de la PR #14 par le mainteneur. Première action ensuite : vérifier que les cinq issues sont fermées, puis traiter avec lui la rubrique 3.

## 2. En cours, et pourquoi

Rien n'est engagé sans être terminé. Ce qui n'est écrit nulle part ailleurs :

- **Limite connue de `controle_preambule.sh`** (mesuré par `audit`) : un `\begin{verbatim}` ou `\begin{lstlisting}` jamais refermé, placé avant le premier `\documentclass`, fait classer un vrai document comme fragment. Laissé tel quel : un document parti de la charte a `\documentclass` en ligne 1, et le fragment ignoré est affiché. Correction possible : conclure « document » si une citation n'est jamais refermée. Les noms `minted` et `\lstinline` ne sont pas reconnus comme citations (faux rouge).
- **Scripts de test hors dépôt** (mesuré) : les scénarios de #6, #8 et #9 étaient dans le répertoire temporaire de la session et disparaissent avec elle ; le tableau des 66 formes de #6 est en commentaire de la PR.
- **Projets déjà créés depuis le modèle** (supposé) : en reprenant cette PR, leurs documents LaTeX devront recopier les lignes-marques de la charte, sinon le contrôle requis les refuse.
- **Accès GitHub en session cloud** (mesuré) : `gh api` fonctionne, les outils `mcp__github__*` sont absents.

## 3. En attente du mainteneur

1. **Fusion de la PR #14**, par commit de fusion.
2. **« CI verte » (`CLAUDE.md`, « Git et GitHub »)** : dire si la règle compte le job non requis « Compilation LaTeX ». La session l'a attendu par prudence.
3. **Packages supplémentaires dans un document LaTeX** : la règle « préambule repris sans modification » (ADR 0003) les interdit, et le contrôle requis les refuse désormais (`\usepackage{listings}` : code 1, mesuré). Garder la règle, ou ajouter à la charte un quatrième passage adaptable `packages`.
4. **Issues proposées, non créées** (`needs-triage`) :
   - **« circuit-technique : options mal formées encore acceptées »** (`enhancement`) : `76 --approfondi xhigh`, `76 --approfondi --effort high` partent sur `coder-approfondi` en `medium`, `76 --effort=high` sur `coder` ; même comportement dans outil_usp, que #6 demandait de reproduire. Refuser toute option inconnue après le numéro, dans les deux dépôts.
   - **« journal des agents : relever l'effort »** (`enhancement`) : Claude Code l'expose maintenant (ADR 0006).
   - **« issue-tracker.md : `gh` est disponible en session cloud »** (`documentation`) : le tableau des voies d'accès le dit absent.
5. **Annotation de l'écart (f) de l'ADR 0015 d'outil_usp**, après la fusion (#6) : dans l'autre dépôt, non faite.
6. **Points du handoff précédent** (`git show 44553b5:docs/handoff.md`, rubrique 3, points 2 à 6), que cette branche n'a pas traités.

## 4. Renvois

- PR #14 : objet, contrôles ; en commentaire, formes testées et bilan du journal des agents.
- Décisions du 31 décembre 2026 : `docs/adr/0006-fiches-jumelles-confirmees.md` (#5) ; job LaTeX non requis, annotation de l'ADR 0003 (#8, #9). Annotations des ADR 0001 et 0002.
- Rechargement des fiches : `docs/agents/issue-tracker.md`, constat 3 (#4).
- Commits de la branche : `git log --oneline main..HEAD`.

## 5. Skills, agents et workflows suggérés

- `architect`, si le mainteneur ajoute un passage `packages` à la charte (ADR 0003 à annoter).
- Workflow `circuit-technique`, pour les issues de la rubrique 3 une fois créées, `BATTERIES` étant à renseigner d'abord.
