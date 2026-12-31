---
status: accepted
date: 2026-12-31
---

# architect et expert gardent deux fiches chacun, bien que l'effort puisse être passé à l'appel

## Contexte

L'ADR 0001 (décision 1) a donné deux fiches à `architect` et à `expert` : la fiche de base (effort `medium`, 40 tours, routine) et la fiche `-approfondi` (effort `high`, 80 tours, jugement). Motif d'alors : l'effort ne pouvait pas être passé à l'appel de l'outil `Agent`. Il le peut depuis Claude Code 2.1.292. L'annotation du 2026-10-18 de l'ADR 0001 l'a noté sans réexaminer la décision ; l'issue #5 demande de trancher.

Vérifié le 31 décembre 2026 (Claude Code 2.1.358) :

- **Effort et modèle à l'appel** : l'outil `Agent` accepte `effort` et `model`. La documentation des sous-agents décrit `effort` comme un paramètre que Claude peut passer quand on le lui demande (« When you ask Claude to run a non-fork subagent at a specific effort level ») et qui l'emporte sur la fiche.
- **Plafond de tours** : l'outil `Agent` n'a pas de paramètre `maxTurns` ; la documentation ne décrit ce réglage que comme un champ de la fiche.
- **Journal** : `.claude/hooks/journal_agents.sh` note le nom de la fiche et les modèles servis, pas l'effort. Claude Code expose pourtant ce dernier : les transcripts des sous-agents portent un champ `effort`, et la documentation des hooks annonce `effort` dans l'entrée de `SubagentStop`. L'argument de l'issue selon lequel l'effort passé à l'appel « n'est observable nulle part » ne tient donc plus.
- **Concordance** : la CI lance `bash .claude/outils/fiches_jumelles.sh --verifier`, qui réussit.

## Décision

Arrêtée par le mainteneur le 31 décembre 2026 (« Garder les deux fiches »), entre les deux options de l'issue #5. Il n'a pas donné d'autre motif ; l'option lui était présentée avec deux arguments : le niveau visible dans le journal, et le plafond de tours distinct, qui ne se passe pas à l'appel.

1. `architect` et `expert` gardent chacun leurs deux fiches. La décision 1 de l'ADR 0001 est confirmée ; son motif d'origine, caduc, est remplacé par ceux du point 2.
2. Motifs retenus, tirés de l'issue et vérifiés ci-dessus :
   - **plafond de tours** : 40 en routine, 80 en jugement ; seule la fiche peut le fixer ;
   - **traçabilité** : le nom de la fiche donne le niveau dans le journal actuel et dans les lignes de PR, sans autre outil ;
   - **coût d'entretien faible** : les fiches `-approfondi` sont générées et contrôlées par la CI, et le script reste nécessaire pour `coder-approfondi` (ADR 0002).
3. Sans changement : le paramètre `effort` de l'appel ne remplace pas le choix de la fiche. Pour `architect` et `expert`, il sert aux seuls réglages déjà prévus au-delà de `high` (`docs/agents/routage.md`, § 2 ; ADR 0005).

## Options écartées

- **Une seule fiche par rôle, effort `high` passé à l'appel pour le jugement** (option B) : deux fichiers de moins et une matrice plus simple, mais :
  - un seul plafond de tours pour les deux niveaux : 40 tours risqueraient d'interrompre une mission de jugement, 80 borneraient moins la routine ;
  - le journal actuel ne distinguerait plus les deux niveaux (y ajouter l'effort lèverait cette objection) ;
  - le niveau dépendrait d'un paramètre à ne pas oublier : sans lui, la mission de jugement tournerait en `medium` sans que rien ne le signale. `CLAUDE.md` devrait donc le demander pour chaque mission de jugement.

## Conséquences

- Aucune fiche, aucun script ni aucun contrôle de CI ne change. ADR 0001 annoté ; `docs/agents/routage.md` (§ 2) mis à jour pour donner les motifs actuels.
- Effet sur les résultats : aucun (organisation des agents seulement).
- Ce que l'ADR ne règle pas : l'ajout de l'effort au journal, désormais possible. À rouvrir si l'outil `Agent` accepte un plafond de tours à l'appel : l'option B perdrait alors son principal inconvénient.

Issues : #5.

**Annotation du 2026-12-31** (issue #16) : le point laissé ouvert est réglé, le journal relève l'effort et le bilan le distingue. Mesuré (Claude Code 2.1.358) : `app-review` appelé avec `effort: "low"`, puis sans ce paramètre (fiche `high`), donne `low`, puis `high`, dans l'entrée de `SubagentStop` (`effort.level`) comme dans le transcript, et deux lignes au bilan (entrées du hook rejouées avec le script modifié). L'objection du journal opposée à l'option B est donc levée. La décision ne change pas : le plafond de tours ne se fixe toujours que dans la fiche, et un effort oublié à l'appel ne serait vu qu'après coup.
