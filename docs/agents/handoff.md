# Handoff

Le handoff est la passation d'une session à la suivante : le fichier unique `docs/handoff.md` de la branche de travail. La règle est dans `CLAUDE.md`, « Git et GitHub » ; la décision, dans l'ADR 0004. Ce document donne les étapes et la trame.

## Quand

| Situation | Conduite |
|---|---|
| Le mainteneur dit « rédige le handoff », sur la branche de travail | « Écrire », une fois terminées les tâches qu'il a autorisées |
| La branche de travail est terminée | « Écrire » d'office, puis « Sortir du brouillon » |
| Le mainteneur dit « lis le handoff » | « Lire » |
| Correctif rapide | Pas de handoff : le corps de la PR du correctif en tient lieu. Si le mainteneur en demande un, lui demander où le déposer |
| Aucune branche de travail ouverte | Lecture : le handoff de `main` fait foi. Écriture : demander au mainteneur où le déposer, sans rien écrire |

La commande `/handoff` du plugin `mattpocock-skills` écrit dans le répertoire temporaire. Dans ce dépôt, elle vaut « rédige le handoff » : la destination est `docs/handoff.md`, et le contenu suit la trame ci-dessous, qui reprend les principes de ce skill.

## Écrire

1. **Terminer les tâches autorisées.** Si l'une bute sur un point de décision (visa, question de fond, batterie en échec que la session ne sait pas corriger), s'arrêter là : le handoff dira ce qui reste et pourquoi.
2. **Commiter et pousser ce qui peut l'être.** Le handoff décrit des commits faits ; un travail qui ne peut pas être commité (en attente de visa) est décrit en rubrique 2.
3. **Mesurer l'état** : la tête (`git rev-parse --short HEAD`, le dernier commit avant celui du handoff), les batteries de `CLAUDE.md`, « Commandes », sur cette tête, et la CI de cette tête.
4. **Réécrire `docs/handoff.md` en entier**, selon la trame et les règles de rédaction.
5. **Commiter ce fichier seul**, domaine `docs:`, et pousser. C'est le dernier commit de la session.
6. **Donner dans la réponse** le chemin du fichier et le SHA de son commit.

## Sortir du brouillon

En fin de branche de travail, dans cet ordre :

1. revue finale complète et ses corrections (règle 10) ;
2. handoff de fin de branche (« Écrire ») ;
3. `bash .claude/outils/controle_handoff.sh` au statut 0 : le dernier commit de la branche ne modifie que `docs/handoff.md`. Cocher la case « Handoff à jour » de la PR et y citer la sortie du script ;
4. CI verte sur le commit du handoff, tête de la PR : le script contrôle le dépôt local, donc vérifier que le SHA qu'il affiche est bien celui qui est poussé et que la CI a jugé ;
5. sortie du brouillon par la session, qui rend la main au mainteneur pour la fusion.

Tout commit postérieur au handoff (correction, fusion de `main` après un correctif rapide) le périme : reprendre aux étapes 2 à 4 avant la sortie du brouillon, ou avant de rendre la main si la PR en est déjà sortie.

## Lire

1. Se placer sur la branche de travail (`CLAUDE.md`, « Session cloud ») ; sans branche ouverte, sur `main`.
2. Lire `docs/handoff.md`.
3. Lister les commits qui l'ont suivi et les signaler au mainteneur, le handoff ne les décrivant pas :

   ```bash
   git log --oneline "$(git log -1 --format=%H -- docs/handoff.md)..HEAD"
   ```

4. Vérifier avant de s'y fier toute affirmation marquée « supposé ».

## Trame

```markdown
# Handoff — <branche> (<date>, cours de branche | fin de branche)

> *Rédigé par la session principale (IA).* État mesuré : tête `<SHA>` ; batteries <résultat, ou « non lancées » avec la raison> ; CI <état>.

## 1. Suite prévue

Objet de la prochaine session et première action.

## 2. En cours, et pourquoi

Ce qui est engagé et non terminé ; les raisons et les pistes écartées qui ne sont écrites nulle part ailleurs.

## 3. En attente du mainteneur

Décisions, visas, issues proposées non créées.

## 4. Renvois

PR, issues, ADR, commits, feuille de route : chemin, numéro ou SHA.

## 5. Skills, agents et workflows suggérés

Ce que la prochaine session devrait appeler, et pour quoi.
```

Une rubrique sans objet garde son titre et porte « Rien ».

## Règles de rédaction

- **Renvoyer plutôt que recopier** : ce qui est déjà écrit dans la PR, un ADR, une issue, un message de commit ou la feuille de route se cite par chemin, numéro ou SHA. Le handoff porte ce qui n'existe nulle part ailleurs.
- **Mesuré ou supposé** : une affirmation sur l'état du dépôt s'adosse à une mesure (commande et sortie, SHA) ; ce qui n'a pas été vérifié est marqué « supposé ». La session suivante se fie au handoff sans le recontrôler.
- **Orienté vers la suite** : si le mainteneur a dit à quoi servira la prochaine session, le handoff garde ce qui sert cet objet.
- **Lisible à froid** : quelqu'un qui n'a pas suivi la session sait quoi faire ensuite. Court : une fraction de la conversation.
- **Aucun secret ni donnée personnelle** : le dépôt peut être public.
