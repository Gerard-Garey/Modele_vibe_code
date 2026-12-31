#!/usr/bin/env bash
###############################################################################
#  .claude/hooks/journal_agents.sh  --  HOOK SubagentStop DE CLAUDE CODE
#
#  Ajoute une ligne JSON par sous-agent termine a
#  .claude/journal-agents.jsonl (non versionne) : date, agent, identifiant,
#  modeles servis, effort, nombre d'appels au modele, contexte au dernier
#  appel (tokens d'entree, cache compris) et duree, lus dans le transcript du
#  sous-agent (sauf l'effort, voir plus bas). Sert a calibrer la politique de routage
#  (docs/agents/routage.md, § 7 et § 8) et a relever le modele servi et
#  l'effort, que la session principale compare a ce qui a ete demande (non
#  visible du hook, § 5.3).
#
#  L'effort (chaine, ou null s'il n'est pas expose) est le champ effort.level
#  de l'entree du hook, a defaut le dernier champ effort lu sur les lignes
#  'assistant' du transcript.
#
#  N'ecrit aucune ligne quand tout est reuni : agent_type present dans l'entree
#  et vide, chemin du transcript connu, mais ni fichier transcript ni fichier
#  .meta.json. Mesure (31 decembre 2026, Claude Code 2.1.358, une entree
#  captee) : c'est le cas d'un sous-agent que la session n'a pas lance et qui se
#  termine juste apres un tour de la session principale. Deduit de son dernier
#  message, redige comme un message de l'utilisateur : il sert a suggerer le
#  suivant. Tout autre sous-agent aux memes champs serait ecarte aussi. Un agent
#  nomme sans transcript, une entree sans cle agent_type ou un .meta.json
#  illisible ne sont pas ecartes.
#
#  Ne releve pas les tokens de sortie (valeurs partielles de streaming dans le
#  transcript). Le transcript est ecrit de facon asynchrone : appels et
#  contexte sont des minorants possibles.
#  N'echoue jamais et n'ecrit rien sur la sortie standard : une session sans
#  Python, ou un transcript illisible, se poursuit sans journal.
###############################################################################

entree="$(cat)"
racine="${CLAUDE_PROJECT_DIR:-$(pwd)}"

py=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c "import json" >/dev/null 2>&1; then py="$c"; break; fi
done
[ -n "$py" ] || exit 0

ENTREE="$entree" JOURNAL="$racine/.claude/journal-agents.jsonl" "$py" - <<'PY' >/dev/null 2>&1 || true
import json, os
from datetime import datetime, timezone

e = json.loads(os.environ.get("ENTREE") or "{}")
aid = e.get("agent_id") or ""
chemin = e.get("agent_transcript_path") or ""
if not chemin and aid and e.get("transcript_path"):
    base = e["transcript_path"][:-len(".jsonl")] if e["transcript_path"].endswith(".jsonl") else e["transcript_path"]
    chemin = os.path.join(base, "subagents", "agent-%s.jsonl" % aid)

meta = chemin[:-len(".jsonl")] + ".meta.json" if chemin else ""
agent = e.get("agent_type") or ""
if not agent and meta:
    try:
        agent = json.load(open(meta, encoding="utf-8")).get("agentType", "")
    except Exception:
        pass

# sous-agent interne de Claude Code (voir l'en-tete) : pas de ligne
if (e.get("agent_type") == "" and not agent and chemin
        and not os.path.exists(chemin) and not os.path.exists(meta)):
    raise SystemExit

modeles, ids, contexte, debut, fin = [], set(), None, None, None
effort_transcript = None
if chemin and os.path.exists(chemin):
    for ligne in open(chemin, encoding="utf-8"):
        try:
            d = json.loads(ligne)
        except Exception:
            continue
        t = d.get("timestamp")
        if t:
            debut = debut or t
            fin = t
        if d.get("type") != "assistant":
            continue
        m = d.get("message") or {}
        if (m.get("model") or "").startswith("<"):
            continue  # message <synthetic> : aucun appel au modele
        if m.get("model") and m["model"] not in modeles:
            modeles.append(m["model"])
        if m.get("id"):
            ids.add(m["id"])
        if isinstance(d.get("effort"), str) and d["effort"]:
            effort_transcript = d["effort"]
        u = m.get("usage") or {}
        if u:
            contexte = sum(int(u.get(k) or 0) for k in ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens"))

def iso(x):
    return datetime.fromisoformat(x.replace("Z", "+00:00"))

duree = None
if debut and fin:
    try:
        duree = round((iso(fin) - iso(debut)).total_seconds())
    except Exception:
        pass

effort = e.get("effort")
effort = effort.get("level") if isinstance(effort, dict) else None
if not (isinstance(effort, str) and effort):
    effort = effort_transcript

ligne = {
    "date": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "session": e.get("session_id", ""),
    "agent": agent,
    "id": aid,
    "modeles": modeles,
    "effort": effort,
    "appels": len(ids),
    "contexte_final": contexte,
    "duree_s": duree,
}
with open(os.environ["JOURNAL"], "a", encoding="utf-8") as f:
    f.write(json.dumps(ligne, ensure_ascii=False) + "\n")
PY
exit 0
