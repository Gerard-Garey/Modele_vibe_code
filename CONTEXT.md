# Glossaire

Vocabulaire à employer tel quel dans le code, la documentation, les issues et les comptes rendus d'agents. Un terme nouveau ou précisé est ajouté par `architect`.

## Domaine

**À ADAPTER** : un terme par entrée, sa définition, et les synonymes écartés.

- **<terme>** : <définition>. *Ne pas dire* : <synonyme écarté>.

## Organisation du travail

- **Branche de travail** : l'unique branche `claude/…` en cours, au périmètre fermé d'issues, portée par une PR brouillon vers `main`. Exception : le périmètre d'une branche de revue de version se constitue en séance (ADR 0005).
- **Correctif rapide** : modification hors périmètre qui laisse les résultats strictement identiques, touche un seul domaine de commit et pas la documentation de fond ; branche temporaire partie de `main`, PR directe.
- **Handoff** : passation d'une session à la suivante, écrite dans le fichier unique `docs/handoff.md` de la branche de travail et portée par un commit qui ne contient que ce fichier, le dernier de la session. La PR ne sort du brouillon que si ce commit est aussi le dernier de la branche (ADR 0004).
- **Tableau avant / après** : pour un commit qui change un résultat, une ligne par grandeur modifiée (avant, après, écart, explication).
- **Visa** : approbation d'un tableau avant / après — par le mainteneur pour un résultat final ou un verdict, par `expert` sinon. Sans visa, rien n'est commité.
- **Surface d'impact documentaire** : liste, dans le commit proposé par `coder`, des endroits de la documentation que la modification oblige à rouvrir ; point de départ de `docwriter`.
- **Constat** : défaut du code relevé par un vérificateur, avec gravité (bloquant / majeur / mineur), `fichier:ligne` et mesure exécutée. Conduit à une reprise ou à un arrêt.
- **Question pour `expert`** : doute sur le fond, qui n'est pas un défaut du code ; ne relance pas `coder`.
- **Audit léger** : lecture du diff et des fonctions touchées avec leurs appelants et appelés.
- **Revue finale complète** : lecture de tout `git diff main...HEAD`, batteries complètes et scénarios adverses, avant la sortie du brouillon. Sur une branche de revue de version, elle porte sur ce qui suit l'audit de version (ADR 0005).
- **Mesure** : commande exécutée et sa sortie, qui fonde une affirmation sur le comportement du code.
- **Consultation** : un appel d'un agent de pilotage ou de fond par la session principale ; se termine par un bloc « Retour » (statut `complet`, `partiel` ou `revue requise`).
- **Routine / jugement** : les deux niveaux d'une consultation d'`architect` ou d'`expert` — fiche de base (Opus, effort `medium`) ou fiche `-approfondi` (Opus, effort `high`) ; voir `docs/agents/routage.md`. La relecture de fond d'une revue de version emploie la fiche `-approfondi` à un effort supérieur, sans que ce soit une escalade (ADR 0005). Vaut pour `architect` et `expert` seulement : `coder-approfondi` suit d'autres règles (entrée `coder` / `coder-approfondi`).
- **`coder` / `coder-approfondi`** : fiche de réalisation par défaut (Sonnet, effort `high`) et sa variante générée au même corps (Opus, effort `medium`), employée d'office en circuits 1 et 2, ailleurs sur accord du mainteneur au cas par cas, sauf pour l'inventaire d'une revue de version, où l'accord est permanent (ADR 0005) ; ce choix n'est pas une escalade au sens de `docs/agents/routage.md` (§ 5) : ni dossier ni plafond chiffré (§ 10, ADR 0002).
- **Escalade** : passage d'une consultation à un niveau supérieur, hausse d'effort (routine → jugement) ou changement de modèle (Opus → Fable), sur un critère observable ; distincte de la **relance ciblée** (même agent, même fiche, retour incomplet) et de la demande d'information.
- **Question** (routage) : la question résiduelle d'une consultation, rattachée à une issue ou à une mission ; unité des plafonds de `docs/agents/routage.md` (§ 5.2) ; la reformuler ne remet pas ses plafonds à zéro.
- **Charte graphique** : `docs/latex/charte_graphique.tex`, préambule et corps d'exemple dont part tout document LaTeX du projet ; préambule repris sans modification, sauf le contenu placé entre les lignes-marques `% adaptable-debut: <nom>` et `% adaptable-fin: <nom>` (ADR 0003).
- **Dossier d'escalade** : question résiduelle, contraintes, conclusions établies, sources, tentatives, contradictions et preuve attendue, transmis à la consultation suivante pour éviter une nouvelle revue globale.
- **Version** : état du projet exploitable sur un périmètre annoncé, atteint par une suite de branches et déclaré dans la feuille de route ; elle est close par la fusion de sa revue de version (la dernière, s'il y a eu un plan de correction). Un projet peut n'en déclarer aucune. *Ne pas dire* : « livraison » (remise à un destinataire, qui peut avoir lieu sans version).
- **Revue de version** : relecture complète d'une version achevée, fond puis code, sur une branche réservée, avant le cadrage de la version suivante ; elle réexamine aussi les décisions structurantes de la version (ADR 0005). *Ne pas dire* : « relecture de version », « branche finale », « revue finale » (celle-ci porte sur une branche).
- **Décision structurante** : choix qui engage une méthode, un résultat, un contrat entre modules, l'architecture ou l'organisation du travail, et sur lequel il serait coûteux de revenir ; peu importe qui l'a pris et s'il est écrit quelque part.
- **Inventaire** (revue de version) : recensement, sans jugement, des décisions structurantes d'une version.
- **Constat de version** : point qu'une revue de version soumet au mainteneur, chacun par sa propre question. Deux natures : **défaut** (quelque chose est faux ; bloquant ou majeur) ou **décision à reconfirmer** (rien n'est faux, mais le choix n'allait pas de soi, ou son contexte a changé). À ne pas confondre avec le **constat** d'un audit de branche, toujours un défaut du code ; « constat » seul convient dans un texte qui traite de la revue de version, pas ailleurs.
- **Défaut mineur** (revue de version) : défaut qui ne change ni un résultat, ni une décision, ni l'usage de la version ; ce n'est pas un constat de version.
- **Séance** : moment d'une revue de version où le mainteneur tranche les constats de version ; la première porte sur le fond et l'architecture, la seconde sur le code et l'interface.
- **Théorie arrêtée** : ce que le code doit réaliser après la première séance, c'est-à-dire la documentation de fond, les exigences et les ADR de fond, modifiés par les décisions de cette séance ; référence de l'audit de version.
- **Audit de version** : lecture par `audit` de tout le code et de tous les tests d'une version, contre la théorie arrêtée, et du diff des corrections de la première séance qui touchent les règles du projet ou les exigences. Distinct de l'audit léger et de la revue finale complète, qui ne portent que sur un diff.
- **Plan de correction** : suite de branches qui corrige une version dont les défauts ou les corrections sont trop nombreux pour sa branche de revue, et que termine une nouvelle revue de version.
