---
status: accepted
date: 2026-12-05
---

# Handoff dans le fichier unique `docs/handoff.md`, dernier commit de la branche de travail, exigé à jour avant la sortie du brouillon

## Contexte

Depuis le commit `a175beb` (PR #2, correctif rapide fusionné le 10 octobre 2026, sans ADR), `CLAUDE.md`, « Git et GitHub », demandait de rédiger le handoff « en commentaire de la PR en cours […], jamais dans un fichier du dépôt ».

Le mainteneur remplace cette règle. Motif qu'il a exprimé : une session qui reprend n'a qu'à se placer sur la branche de travail et lire un fichier du dossier `docs/`. Aucune mesure n'appuie la décision.

Le skill `handoff` du plugin `mattpocock-skills` (version 1.3.1 installée dans la session) écrit son document dans le répertoire temporaire du système, « not the current workspace » : sans règle du dépôt, `/handoff` et « rédige le handoff » auraient deux destinations (point 13).

## Décision

Arrêtée par le mainteneur le 5 décembre 2026, en entretien (quinze questions, skill `grilling` du même plugin). Elle remplace la puce « Handoff en commentaire de PR » de `CLAUDE.md`.

1. **Fichier** : le handoff est le fichier unique `docs/handoff.md`, réécrit en entier à chaque passation. Les précédents se lisent dans l'historique git. Il n'est jamais supprimé et arrive donc dans `main` à la fusion.
2. **« Rédige le handoff »** : la session termine les tâches que le mainteneur a autorisées, puis rédige. Si une tâche bute sur un point de décision (visa, question de fond, batterie en échec qu'elle ne sait pas corriger), elle s'arrête là sans forcer et rédige quand même le handoff, qui dit ce qui reste et pourquoi.
3. **Commit** : un commit de domaine `docs:` qui ne contient que `docs/handoff.md`, le dernier de la session, poussé. La réponse de la session donne le chemin et le SHA.
4. **Fin de branche de travail** : la session rédige un handoff d'office, même sans demande du mainteneur. En cours de branche, seulement sur demande.
5. **Verrou** : la PR de la branche de travail ne sort pas du brouillon tant que le handoff n'est pas à jour, c'est-à-dire tant que le dernier commit de la branche n'est pas celui du handoff. Tout commit postérieur (correction après revue, fusion de `main` après un correctif rapide) oblige à le réécrire avant la sortie du brouillon, ou avant de rendre la main pour la fusion si la PR est déjà sortie.
6. **Contrôle du verrou** : le script `.claude/outils/controle_handoff.sh` vérifie que le dernier commit ne modifie que `docs/handoff.md` ; la session le lance avant la sortie du brouillon et cite sa sortie. Le modèle de PR gagne une case « Handoff à jour ». Pas de job de CI.
7. **Sortie du brouillon** : par la session, une fois la CI verte constatée sur le commit du handoff ; elle rend ensuite la main au mainteneur pour la fusion.
8. **Correctifs rapides** : aucun `docs/handoff.md` sur une branche de correctif rapide, ni d'office ni sur demande ; le corps de la PR du correctif en tient lieu. Si le mainteneur demande un handoff à ce moment-là, la session demande où le déposer.
9. **Sans branche de travail ouverte** : en lecture, le handoff de `main` fait foi ; en écriture, la session demande où le déposer et n'écrit rien (aucun push direct sur `main`).
10. **Lecture** : seulement quand le mainteneur le demande (« lis le handoff »), pas à chaque démarrage. La session lit `docs/handoff.md` à la tête de la branche de travail et signale les commits faits après lui.
11. **Contenu** : la trame du skill `handoff`, adaptée au dépôt.
    - En-tête : branche, date, nature (cours ou fin de branche), mention « Rédigé par la session principale (IA) », état mesuré (tête, batteries).
    - Cinq rubriques : (1) Suite prévue ; (2) En cours, et pourquoi ; (3) En attente du mainteneur (décisions, visas, issues proposées non créées) ; (4) Renvois (PR, issues, ADR, commits, feuille de route : chemin, numéro, SHA, jamais recopiés) ; (5) Skills, agents et workflows suggérés.
    - Règles : ne rien recopier de ce qui est écrit ailleurs ; marquer chaque affirmation « mesuré » ou « supposé » ; aucun secret ni donnée personnelle ; court, lisible à froid.
12. **Où vit la trame** : `CLAUDE.md` porte la règle en quelques lignes et renvoie à `docs/agents/handoff.md` (trame, écriture, lecture). Le `docs/handoff.md` du dépôt modèle est un vrai handoff, celui de sa dernière branche ; le README, « Démarrer un projet à partir du modèle », gagne une étape : supprimer le `docs/handoff.md` hérité du modèle.
13. **Skill `/handoff` du plugin** : dans ce dépôt, la règle prime. Tout handoff, y compris demandé par `/handoff`, s'écrit dans `docs/handoff.md` ; les principes de contenu du skill restent.

## Options écartées

Les raisons sont celles retenues pendant l'entretien ; « sans raison consignée » quand aucune n'a été notée.

- **Commentaire de PR** (règle antérieure) : remplacé par la décision, pour le motif donné en contexte.
- **Un fichier par branche, ou un fichier daté par handoff** : la session devrait chercher le bon ; un chemin fixe se lit sans recherche.
- **Handoff joint au dernier commit de tâche** : il serait écrit avant que l'état final existe, ne pourrait citer ni le SHA ni les batteries mesurées dessus, et se mêlerait à un commit qui peut porter un tableau avant / après.
- **« À jour » = un handoff de fin de branche existe**, sans exiger qu'il soit le dernier commit : le handoff pourrait être en retard sur la tête reçue par `main`.
- **Handoff sur une branche de correctif rapide, même sur demande** : conflit possible sur le fichier quand `main` est fusionnée dans la branche de travail, et exception à « un seul domaine de commit ».
- **Branche dédiée au handoff quand aucune branche de travail n'est ouverte** : sans raison consignée.
- **Lecture à chaque démarrage de session** : le handoff serait lu même quand il ne sert pas.
- **Contenu en cinq rubriques de compte rendu** (État, Fait, Reste à faire, Points ouverts, Escalades) : « Fait » et « Escalades » doublent les commits et la PR.
- **Trame du skill telle quelle** : elle n'a pas de rubrique « En attente du mainteneur ». **Contenu libre** : sans raison consignée.
- **Job de CI pour le verrou** : la CI ne distingue pas une branche de travail d'un correctif rapide (aucune convention de nom) et échouerait à chaque commit de cours de branche.
- **Case de PR seule, sans script** : contraire au principe 7 des workflows (`CLAUDE.md` : « tout contrôle mécanique est un script »).
- **Trame entière dans `CLAUDE.md`** : elle serait chargée à chaque session.
- **Gabarit vide à `docs/handoff.md`** : le dépôt modèle n'appliquerait pas sa propre règle.
- **Skill de projet** : un mécanisme de plus, et un nom en collision avec `/handoff` du plugin.
- **Deux usages distincts** (`docs/handoff.md` pour « rédige le handoff », répertoire temporaire pour `/handoff`) : risque de confusion.
- **Sortie du brouillon par le mainteneur** : sans raison consignée.

## Conséquences

- Fichiers :
  - `CLAUDE.md` : puce « Handoff en commentaire de PR » remplacée ; verrou rappelé à la règle 10 ;
  - `docs/agents/handoff.md` (nouveau) : trame, écriture, lecture ;
  - `.claude/outils/controle_handoff.sh` (nouveau) ;
  - `README.md` : étape ajoutée à « Démarrer un projet à partir du modèle » ;
  - `.github/pull_request_template.md` : case « Handoff à jour » ;
  - `CONTEXT.md` : entrée « Handoff » ;
  - `docs/handoff.md` : créé par le dernier commit de la branche `claude/handoff-fichier`, première application de la règle.
- Aucune fiche d'agent ni aucun job de CI modifié.
- Effet sur les résultats : aucun (organisation du travail seulement).
- Relevé par `architect`, à la rédaction :
  - la tête citée dans l'en-tête (point 11) est le parent du commit du handoff, un fichier ne pouvant pas contenir le SHA du commit qui le porte ; le SHA du commit du handoff est celui que donne la réponse de la session (point 3) ;
  - `docs/handoff.md` est écrit par la session principale et n'est pas de la documentation de fond : la règle 9 (passage unique de `docwriter`) est inchangée.
- Ce que l'ADR ne règle pas :
  - **projets déjà créés depuis le modèle** : la règle ne les atteint pas ; leur alignement se fait à la main, hors de ce dépôt ;
  - **verrou non imposé par la machine** : ni la CI ni le ruleset de `main` ne l'imposent (point 6) ; il repose sur la session, par le script et la case du modèle de PR ;
  - **contrôle de forme seulement** : le script établit que le dernier commit ne touche que `docs/handoff.md` ; il ne dit ni si ce handoff est de fin de branche, ni si son contenu est exact.

Issues : aucune (branche `claude/handoff-fichier`, ouverte sur instruction du mainteneur).

**Annotation du 2026-12-05** (revue finale de la branche `claude/handoff-fichier` ; rédigée par `architect`, à confirmer par le mainteneur) : précision de lecture des points 5, 9 et 10, sans décision nouvelle. Une branche de travail dont la PR est sortie du brouillon sans être fusionnée reste, pour le handoff, la branche de travail : le handoff se lit à sa tête (point 10) et s'y réécrit après tout nouveau commit (point 5, « si la PR est déjà sortie »). Le point 9 ne vise que le cas où aucune PR de branche de travail n'est ouverte, en brouillon ou non. La puce « Session cloud » de `CLAUDE.md` et l'entrée « Branche de travail » de `CONTEXT.md`, qui identifient la branche de travail par sa PR brouillon, ne sont pas modifiées : la précision est portée par `docs/agents/handoff.md` (« Quand », « Lire »).

**Annotation du 2026-12-22** (ADR 0005, revue de version) : le point 7 est complété. L'événement `ready_for_review` ajouté à la CI la relance à la sortie du brouillon ; la session attend ce second passage vert avant de rendre la main, pour toute branche de travail (`docs/agents/handoff.md`, « Sortir du brouillon », étape 5).
