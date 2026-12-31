# Suivi des issues : GitHub

Les issues et les specs de ce dépôt sont des issues GitHub de `<propriétaire>/<dépôt>` (**À ADAPTER**). **La voie d'accès dépend de l'environnement et de la session** : la CLI `gh` sur le poste local ; en session cloud, les outils `mcp__github__*` s'ils sont présents, sinon `gh api` (API REST) par `Bash`.

| | Poste local | Session cloud (31 décembre 2026, Claude Code 2.1.358) |
|---|---|---|
| `gh` | installé (`winget install GitHub.cli`) et authentifié (`gh auth login`) | présent (`/usr/local/bin/gh`) : `gh api` fonctionne, en lecture et en écriture ; `gh issue` et `gh pr` **refusés** (essayés : `gh issue list`, `gh issue view`, `gh pr view` ; HTTP 403, GraphQL indisponible) |
| outils `mcp__github__*` | disponibles | **selon la session** : présents le 22 septembre 2026, absents les 22 et 31 décembre 2026 |
| `GH_TOKEN` / `GITHUB_TOKEN` | — | présents dans l'environnement |

Les six agents de `.claude/agents/` déclarent leurs outils GitHub dans leur frontmatter, selon deux profils : `coder`, `audit`, `docwriter` et `app-review` en lecture seule (`mcp__github__issue_read`, `mcp__github__list_issues`), `architect` et `expert` y ajoutant l'écriture d'issues (`mcp__github__issue_write`, `mcp__github__add_issue_comment`). Aucun ne reçoit d'outil GitHub touchant aux fichiers du dépôt, ce qui préserve la règle « ceux qui vérifient n'écrivent pas ».

## Conventions

Chaque opération, dans les trois voies :

| Opération | Outil MCP | `gh` (poste local) | `gh api` (session cloud sans outils MCP) |
|---|---|---|---|
| Créer une issue | `mcp__github__issue_write`, `method: "create"` (champs `title`, `body`, `labels`) | `gh issue create --title "..." --body "..."` | `gh api repos/{owner}/{repo}/issues -f title="..." -F body=@<fichier> -f 'labels[]=<libellé>'` |
| Lire une issue | `mcp__github__issue_read`, `method: "get"` (puis `get_comments`, `get_labels`) | `gh issue view <n> --comments` | `gh api repos/{owner}/{repo}/issues/<n>`, puis `gh api 'repos/{owner}/{repo}/issues/<n>/comments?per_page=100'` |
| Lister les issues | `mcp__github__list_issues` (filtres `state`, `labels`) | `gh issue list --state open --json number,title,body,labels` | `gh api 'repos/{owner}/{repo}/issues?state=open&per_page=100' --jq '.[] \| select(.pull_request \| not)'` |
| Commenter | `mcp__github__add_issue_comment` | `gh issue comment <n> --body "..."` | `gh api repos/{owner}/{repo}/issues/<n>/comments -F body=@<fichier>` |
| Libellés | `mcp__github__issue_write`, `method: "update"`, champ `labels` | `gh issue edit <n> --add-label` / `--remove-label` | ajouter : `gh api repos/{owner}/{repo}/issues/<n>/labels -f 'labels[]=<libellé>'` ; retirer : `gh api -X DELETE repos/{owner}/{repo}/issues/<n>/labels/<libellé>` |
| Fermer | `mcp__github__issue_write`, `method: "update"`, `state: "closed"` et `state_reason` | `gh issue close <n> --comment "..."` | `gh api -X PATCH repos/{owner}/{repo}/issues/<n> -f state=closed -f state_reason=completed` (ou `not_planned`) |

`owner` et `repo` sont ceux du dépôt (**À ADAPTER**). Avec `gh`, le dépôt se déduit de `git remote -v`, automatiquement dans un clone ; `gh api` remplace de même `{owner}` et `{repo}`, à écrire tels quels.

Avec `gh api` : un champ (`-f`, `-F`) fait passer la requête en `POST`, sauf méthode donnée par `-X` ; `-F body=@<fichier>` lit le corps dans un fichier. L'API REST compte les PR parmi les issues, d'où le filtre `select(.pull_request | not)` (dans le tableau, `\|` se tape `|`). Au-delà de 100 éléments, demander les pages suivantes une à une (`&page=2`…) plutôt que `--paginate`, que la consigne des sessions cloud signale comme pouvant s'arrêter à la première page sans prévenir (non reproduit). Vérifié le 31 décembre 2026 en session cloud : les lectures de ce document et la création d'une PR ; les autres écritures suivent la documentation de l'API REST et n'ont pas été essayées.

Les outils `mcp__github__*` peuvent être différés : s'ils ne figurent pas dans la liste d'outils, les charger avec `ToolSearch` (`select:mcp__github__issue_read`, par exemple). Les sous-agents, eux, n'ont ni `ToolSearch` ni d'autre moyen d'en charger : ils ne disposent que des outils de leur frontmatter. Quand les outils MCP manquent à la session, un sous-agent passe par `Bash` et `gh api`.

### `gh api` et les profils d'agents

`gh api` contourne la granularité des profils ci-dessus : tout agent disposant de `Bash` peut ainsi écrire sur GitHub, quels que soient les outils de son frontmatter. Un agent au profil en lecture seule s'en tient donc aux commandes de lecture ; dans tous les cas, créer une issue reste soumis à l'accord du mainteneur (`CLAUDE.md`, « Git et GitHub »).

## Constats établis (22 septembre 2026 ; constat 3 réécrit le 31 décembre 2026)

Trois points vérifiés en session cloud, consignés pour qu'ils ne soient pas retestés à l'aveugle :

1. **Le champ `tools:` d'un sous-agent accepte les noms MCP**, sous les trois formes : outil nommé (`mcp__github__issue_read`), serveur entier (`mcp__github`) et joker (`mcp__github__*`). Test : trois agents privés de `Bash`, portant chacun une forme, ont tous rendu les métadonnées exactes de l'issue #1, absentes du dépôt.
2. **Seule la forme nommée restreint réellement.** `mcp__github` et `mcp__github__*` donnent la même liste de 56 outils, écriture comprise (`push_files`, `create_or_update_file`, `delete_file`, `merge_pull_request`). D'où le choix des noms explicites dans les frontmatters.
3. **Les fiches de `.claude/agents/` sont rechargées en cours de session, mais en différé** (constat réécrit le 31 décembre 2026, #4) : le frontmatter, le corps et une fiche créée en cours de session ont été pris en compte sans redémarrage, mais après un délai variable (un peu plus d'une minute dans un essai ; dans un autre, toujours rien au bout de près de trois), dont le déclencheur n'est pas établi. Rien ne signale quelle version est servie. Une modification se teste donc de préférence dans une session neuve, démarrée sur une branche qui la porte déjà ; sinon, par une consigne marqueur ajoutée au corps (« commence ta réponse par TEST-CORPS ») et par le modèle servi (`bash .claude/outils/bilan_journal.sh`). Observations, toutes en session cloud (poste local non testé) :
   - 22 septembre 2026 : aucun rechargement observé.
   - 18 octobre 2026, Claude Code 2.1.302 : frontmatter modifié vers 08:22 UTC, nouveau modèle servi à 08:34 ; fiche créée en cours de session disponible.
   - 31 décembre 2026, Claude Code 2.1.358 : fiche modifiée (modèle et corps) à 10:06:16 UTC, encore servie dans son ancienne version vers 10:07:15, dans la nouvelle vers 10:07:30, soit un peu plus d'une minute après ; fiche créée à 10:06:30, inconnue vers 10:07:15, utilisable vers 10:07:30. La même fiche, rétablie à 10:07:42 puis remodifiée à 10:09:32, était encore servie vers 10:10:40 dans sa version de 10:06:16, près de trois minutes après le remplacement de celle-ci.
   - La documentation officielle (`https://code.claude.com/docs/en/sub-agents`, consultée le 31 décembre 2026) annonce une prise en compte en quelques secondes, sans redémarrage : ces délais la contredisent.



## Pull requests comme surface de tri

**PR comme surface de demande : non.** _(Passer à `oui` si ce dépôt traite les PR externes comme des demandes de fonctionnalité ; `/triage` lit ce paramètre.)_

Lorsqu'il vaut `oui`, les PR suivent les mêmes libellés et états que les issues. En session cloud, les outils correspondants sont `mcp__github__pull_request_read` et `mcp__github__list_pull_requests` s'ils sont présents, sinon `gh api` ; sur le poste local, `gh pr` :

- **Lire une PR** : `gh pr view <numéro> --comments`, et `gh pr diff <numéro>` pour le diff. Par `gh api` : `repos/{owner}/{repo}/pulls/<n>`, `'repos/{owner}/{repo}/issues/<n>/comments?per_page=100'` pour les commentaires, et `gh api -H "Accept: application/vnd.github.diff" repos/{owner}/{repo}/pulls/<n>` pour le diff.
- **Lister les PR externes à trier** : `gh pr list --state open --json number,title,body,labels,author,authorAssociation,comments`, puis ne garder que les `authorAssociation` valant `CONTRIBUTOR`, `FIRST_TIME_CONTRIBUTOR` ou `NONE` (écarter `OWNER`/`MEMBER`/`COLLABORATOR`). Par `gh api` : `'repos/{owner}/{repo}/pulls?state=open&per_page=100'`, champ `author_association`.
- **Commenter / étiqueter / fermer** : `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`. Par `gh api` : les commandes des issues (« Conventions »), avec le numéro de la PR.

La PR de la branche de travail s'ouvre en brouillon, sans outils MCP, par `gh api repos/{owner}/{repo}/pulls -f title="..." -f head=<branche> -f base=main -F body=@<fichier> -F draft=true` (essayé le 31 décembre 2026). Pour la sortir du brouillon, le message d'erreur 403 de `gh pr` annonce `gh api -X POST repos/{owner}/{repo}/pulls/<n>/ccr/ready_for_review`, route propre aux sessions Claude Code, non essayée.

GitHub partage une seule numérotation entre issues et PR : un `#42` isolé peut désigner l'une ou l'autre. Résoudre avec `mcp__github__pull_request_read` puis à défaut `mcp__github__issue_read` (ou `gh pr view 42`, puis `gh issue view 42` ; ou `gh api repos/{owner}/{repo}/issues/42`, qui répond dans les deux cas et porte un champ `pull_request` s'il s'agit d'une PR).

## Quand un skill demande de « publier dans le suivi des issues »

Créer une issue GitHub.

## Quand un skill demande de « récupérer le ticket concerné »

Lire l'issue : `mcp__github__issue_read` (`method: "get"`, puis `get_comments`), `gh issue view <numéro> --comments` en local, ou `gh api` (« Conventions »).

## Opérations de wayfinding

Utilisées par `/wayfinder`. Les commandes `gh issue` valent pour le poste local ; en session cloud sans outils MCP, prendre l'équivalent `gh api` (« Conventions »). La **carte** est une issue unique, dont les tickets sont des issues **enfants**.

- **Carte** : une issue unique portant le libellé `wayfinder:map`, dont le corps contient les sections Notes / Décisions à ce jour / Zones floues. `gh issue create --label wayfinder:map`.
- **Ticket enfant** : une issue rattachée à la carte comme sous-issue GitHub (`mcp__github__issue_write` avec `parent_issue_number`, ou `mcp__github__sub_issue_write` ; à défaut, `gh api repos/{owner}/{repo}/issues/<carte>/sub_issues -F sub_issue_id=<id-bdd-enfant>`, avec l'identifiant de base de données de l'enfant). Si les sous-issues ne sont pas activées, ajouter l'enfant à une liste de tâches dans le corps de la carte et placer `Part of #<carte>` en tête du corps de l'enfant. Libellés : `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Une fois pris, le ticket est assigné au développeur qui le pilote.
- **Blocage** : les **dépendances natives d'issues** de GitHub, représentation canonique et visible dans l'interface. Ajouter une dépendance avec `gh api --method POST repos/<owner>/<repo>/issues/<enfant>/dependencies/blocked_by -F issue_id=<id-bdd-bloquant>`, où `<id-bdd-bloquant>` est l'**identifiant de base de données** numérique de l'issue bloquante (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`, et _non_ le `#numéro` ni le `node_id`). GitHub expose `issue_dependencies_summary.blocked_by` (bloquants ouverts uniquement, le verrou effectif). Si les dépendances ne sont pas disponibles, se rabattre sur une ligne `Blocked by: #<n>, #<n>` en tête du corps de l'enfant. Un ticket est débloqué lorsque tous ses bloquants sont fermés.
- **Requête de frontière** : lister les enfants ouverts de la carte (`gh api 'repos/{owner}/{repo}/issues/<carte>/sub_issues?per_page=100'`, ou `gh issue list --state open`, restreint aux sous-issues ou à la liste de tâches de la carte), écarter ceux qui ont un bloquant ouvert (`issue_dependencies_summary.blocked_by > 0`, ou une issue ouverte dans la ligne `Blocked by`) ou un assigné ; le premier dans l'ordre de la carte l'emporte.
- **Prise en charge** : `mcp__github__issue_write` (`method: "update"`, champ `assignees`), `gh issue edit <n> --add-assignee @me`, ou `gh api repos/{owner}/{repo}/issues/<n>/assignees -f 'assignees[]=<login>'` ; première écriture de la session.
- **Résolution** : commenter, puis fermer l'issue (« Conventions »), puis ajouter un pointeur de contexte (résumé + lien) dans la section Décisions à ce jour de la carte.
