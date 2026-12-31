#!/usr/bin/env bash
###############################################################################
#  .claude/outils/controle_preambule.sh  --  preambule des documents LaTeX
#  conforme a la charte
#
#  Compare, ligne a ligne, tout ce qui precede \begin{document} dans chaque
#  document LaTeX du projet a la meme partie de la charte
#  docs/latex/charte_graphique.tex (ADR 0003). Seul est ignore le contenu place
#  entre les lignes-marques des passages adaptables :
#      % adaptable-debut: <nom>
#      % adaptable-fin: <nom>
#  La charte fixe les noms. Chaque document porte les memes marques, une fois
#  chacune, debut avant fin, sans emboitement ; les marques sont elles-memes
#  comparees : en deplacer une est un ecart. Les fins de ligne CRLF sont
#  tolerees.
#
#  Documents controles : les .tex (casse indifferente) suivis par git, ou non
#  suivis et non ignores, hors la charte, qui ont un \documentclass ou un
#  \begin{document} non commente ni cite (verbatim). Un .tex sans l'un ni
#  l'autre est un fragment : ignore et liste.
#
#  Le depot controle est celui du repertoire courant. Le script n'ecrit que
#  dans un repertoire temporaire, qu'il supprime.
#
#  Usage : bash .claude/outils/controle_preambule.sh [--lister] [fichier.tex...]
#    sans fichier : tous les documents du depot ; avec : ceux-la seulement.
#    --lister : affiche les documents (un par ligne, chemin relatif a la racine
#    du depot) sans les comparer ; employe par la compilation en CI.
#  Codes : 0 conforme, ou aucun document ; 1 ecart (fichier:ligne affiches) ;
#          2 controle impossible (hors d'un depot git, charte absente ou aux
#          marques mal formees, fichier introuvable, option inconnue, echec
#          d'une commande).
###############################################################################
set -Eeuo pipefail

# Chemin de la charte, relatif a la racine du depot.
CHARTE="docs/latex/charte_graphique.tex"

# Comparaison octet par octet, quel que soit le poste.
export LC_ALL=C

echec() {
  echo "controle impossible : une commande a echoue (ligne $1 du script), voir son message ci-dessus." >&2
  exit 2
}
trap 'echec $LINENO' ERR

usage() { echo "usage : $0 [--lister] [fichier.tex...]" >&2; exit 2; }

# Partie d'une ligne LaTeX qui precede son commentaire (un % precede d'un
# nombre impair de \ n'en ouvre pas un).
AWK_CODE='
function code(l,   i, c, bs) {
  for (i = 1; i <= length(l); i++) {
    c = substr(l, i, 1)
    if (c == "\\") { bs++; continue }
    if (c == "%" && bs % 2 == 0) return substr(l, 1, i - 1)
    bs = 0
  }
  return l
}
'

# Preambule d'un fichier, sans le contenu des passages adaptables. attendus :
# noms des marques exigees (vide pour la charte, qui les fixe).
# Sortie : des lignes « E <ligne> <message> » si le preambule est mal forme ;
# sinon « N <noms> », puis une ligne « <numero> <texte> » par ligne gardee, et
# pour finir le numero de la ligne de \begin{document}. Separateur : tabulation.
AWK_PREAMBULE="$AWK_CODE"'
function erreur(ligne, message) { print "E\t" ligne "\t" message; ko = 1 }
{
  sub(/\r$/, "")
  if (match(code($0), /\\begin[ \t]*[{]document[}]/)) {
    fin = NR
    avant = substr($0, 1, RSTART - 1)
    if (avant !~ /^[ \t]*$/) { texte[++n] = avant; num[n] = NR }
    exit
  }
  texte[++n] = $0
  num[n] = NR
}
END {
  if (!fin) { erreur(NR ? NR : 1, "\\begin{document} introuvable"); exit }
  nnoms = split(attendus, noms, " ")
  for (k = 1; k <= nnoms; k++) exige[noms[k]] = 1
  for (i = 1; i <= n; i++) {
    if (texte[i] !~ /^% adaptable-(debut|fin): [a-z0-9-]+[ \t]*$/) continue
    m = texte[i]
    sub(/^% adaptable-/, "", m)
    sub(/[ \t]*$/, "", m)
    s = index(m, ": ")
    sorte[i] = substr(m, 1, s - 1)
    nom[i] = substr(m, s + 2)
    if (attendus == "" && !(nom[i] in exige)) { exige[nom[i]] = 1; noms[++nnoms] = nom[i] }
    if (!(nom[i] in exige)) { delete sorte[i]; continue }
    cle = sorte[i] " " nom[i]
    if (++nb[cle] == 1) place[cle] = i
    else erreur(num[i], "marque « % adaptable-" sorte[i] ": " nom[i] " » en double")
  }
  if (!nnoms) erreur(1, "aucune marque « % adaptable-debut: <nom> » dans le préambule")
  for (k = 1; k <= nnoms; k++) {
    d = "debut " noms[k]
    f = "fin " noms[k]
    if (!(d in nb)) erreur(fin, "marque « % adaptable-debut: " noms[k] " » absente du préambule")
    if (!(f in nb)) erreur(fin, "marque « % adaptable-fin: " noms[k] " » absente du préambule")
    if ((d in nb) && (f in nb) && place[d] > place[f])
      erreur(num[place[f]], "marque « % adaptable-fin: " noms[k] " » placée avant son début")
  }
  if (ko) exit
  ouvert = ""
  for (i = 1; i <= n; i++) {
    if (!(i in sorte)) continue
    if (sorte[i] == "fin") ouvert = ""
    else if (ouvert != "") erreur(num[i], "passage « " nom[i] " » ouvert à l’intérieur du passage « " ouvert " »")
    else ouvert = nom[i]
  }
  if (ko) exit
  liste = ""
  for (k = 1; k <= nnoms; k++) liste = liste " " noms[k]
  print "N\t" liste
  dedans = 0
  for (i = 1; i <= n; i++) {
    if ((i in sorte) && sorte[i] == "fin") dedans = 0
    if (!dedans) print num[i] "\t" texte[i]
    if ((i in sorte) && sorte[i] == "debut") dedans = 1
  }
  print fin "\t"
}
'

# Vrai si le fichier a un \documentclass ou un \begin{document} non commente,
# hors \verb et hors environnements verbatim et lstlisting (texte cite).
est_document() {
  awk "$AWK_CODE"'
    function sans_verb(l,   r, d, f) {
      r = ""
      while (match(l, /\\verb[*]?[^A-Za-z*]/)) {
        d = substr(l, RSTART + RLENGTH - 1, 1)
        r = r substr(l, 1, RSTART - 1)
        l = substr(l, RSTART + RLENGTH)
        f = index(l, d)
        l = f ? substr(l, f + 1) : ""
      }
      return r l
    }
    { sub(/\r$/, "") }
    cite { if ($0 ~ /\\end[{]([Vv]erbatim[*]?|lstlisting)[}]/) cite = 0; next }
    {
      l = code(sans_verb($0))
      if (l ~ /\\documentclass([^A-Za-z@]|$)|\\begin[ \t]*[{]document[}]/) { trouve = 1; exit }
      if (l ~ /\\begin[{]([Vv]erbatim[*]?|lstlisting)[}]/ &&
          l !~ /\\end[{]([Vv]erbatim[*]?|lstlisting)[}]/) cite = 1
    }
    END { exit !trouve }' < "$1"
}

# Annotation GitHub : annoter <fichier> <ligne> <message>
annoter() {
  local f="${1//%/%25}"
  f="${f//:/%3A}"
  f="${f//,/%2C}"
  printf '::error file=%s,line=%s::%s\n' "$f" "$2" "$3"
}

# Preambule de <chemin> : ecrit <sortie>.txt (lignes gardees) et <sortie>.num
# (leurs numeros, puis celui de \begin{document}). S'il est mal forme, annote
# chaque erreur sous <nom> et rend 1.
# Appelee dans un test, ou set -e et le trap ne jouent pas : chaque echec de
# commande y est traite explicitement.
preambule() {
  local chemin="$1" nom="$2" sortie="$3" attendus="$4" _ ligne message
  awk -v attendus="$attendus" "$AWK_PREAMBULE" < "$chemin" > "$sortie" || echec $LINENO
  if [ "$(head -c 1 "$sortie")" = E ]; then
    while IFS=$'\t' read -r _ ligne message; do
      annoter "$nom" "$ligne" "$message"
    done < "$sortie"
    return 1
  fi
  sed '1d;$d' "$sortie" | cut -f2- > "$sortie.txt" || echec $LINENO
  sed '1d' "$sortie" | cut -f1 > "$sortie.num" || echec $LINENO
}

# Lignes <debut> a <fin> de <fichier>, cinq au plus, sous l'etiquette <titre>
extrait() {
  local titre="$1" fichier="$2" debut="$3" fin="$4" l
  [ $((fin - debut)) -lt 5 ] || fin=$((debut + 4))
  while IFS= read -r l; do
    printf '    %s : %s\n' "$titre" "$l"
  done < <(sed -n "${debut},${fin}p" "$fichier")
}

# Ecarts entre le preambule de la charte et celui du document <nom>
comparer() {
  local nom="$1" rc=0 entete c1 c2 op d1 d2 ligne
  local ref="$tmp/charte" doc="$tmp/doc"
  diff -a "$ref.txt" "$doc.txt" > "$tmp/diff" || rc=$?
  [ "$rc" -le 1 ] || { echo "controle impossible : diff a echoue sur $nom" >&2; exit 2; }
  [ "$rc" -eq 1 ] || return 0
  while IFS= read -r entete; do
    [[ $entete =~ ^([0-9]+)(,([0-9]+))?([acd])([0-9]+)(,([0-9]+))?$ ]] || continue
    c1=${BASH_REMATCH[1]}; c2=${BASH_REMATCH[3]:-$c1}
    op=${BASH_REMATCH[4]}
    d1=${BASH_REMATCH[5]}; d2=${BASH_REMATCH[7]:-$d1}
    case "$op" in
      a)
        ligne="$(sed -n "${d1}p" "$doc.num")"
        annoter "$nom" "$ligne" "préambule : ligne(s) ajoutée(s) par rapport à la charte"
        extrait "document" "$doc.txt" "$d1" "$d2" ;;
      c)
        ligne="$(sed -n "${d1}p" "$doc.num")"
        annoter "$nom" "$ligne" "préambule : ligne(s) différente(s) de la charte ($CHARTE:$(sed -n "${c1}p" "$ref.num"))"
        extrait "charte  " "$ref.txt" "$c1" "$c2"
        extrait "document" "$doc.txt" "$d1" "$d2" ;;
      d)
        # d1 : derniere ligne du document avant le manque
        ligne="$(sed -n "$((d1 + 1))p" "$doc.num")"
        annoter "$nom" "$ligne" "préambule : $((c2 - c1 + 1)) ligne(s) de la charte absente(s) avant cette ligne ($CHARTE:$(sed -n "${c1}p" "$ref.num"))"
        extrait "charte  " "$ref.txt" "$c1" "$c2" ;;
    esac
  done < "$tmp/diff"
  return 1
}

lister=0
while [ $# -gt 0 ]; do
  case "$1" in
    --lister) lister=1; shift ;;
    --) shift; break ;;
    -*) usage ;;
    *) break ;;
  esac
done

command -v git >/dev/null 2>&1 || { echo "git introuvable : controle impossible." >&2; exit 2; }
if ! racine="$(git rev-parse --show-toplevel 2>/dev/null)"; then
  echo "hors d'un depot git : $PWD" >&2
  exit 2
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

if [ ! -f "$racine/$CHARTE" ]; then
  echo "controle impossible : charte absente ($CHARTE)." >&2
  exit 2
fi
if ! preambule "$racine/$CHARTE" "$CHARTE" "$tmp/charte" ""; then
  echo "controle impossible : charte mal formee ($CHARTE)." >&2
  exit 2
fi
noms="$(sed -n '1s/^N\t//p' "$tmp/charte")"

# Fichiers candidats : chemins a lire et noms a afficher (relatifs a la racine)
chemins=()
affiches=()
if [ $# -gt 0 ]; then
  prefixe="$(git rev-parse --show-prefix)"
  for f in "$@"; do
    [ -f "$f" ] || { echo "fichier introuvable : $f" >&2; exit 2; }
    case "$f" in
      /*) affiches+=("${f#"$racine"/}"); chemins+=("$f") ;;
      *) affiches+=("$prefixe${f#./}"); chemins+=("./$f") ;;
    esac
  done
else
  # Par un fichier : l'echec de git est vu (set -e)
  git -C "$racine" ls-files -z --cached --others --exclude-standard -- ':(icase)*.tex' > "$tmp/liste"
  sort -zu "$tmp/liste" > "$tmp/liste.triee"
  while IFS= read -r -d '' f; do
    [ -f "$racine/$f" ] || continue   # supprime sans git rm
    affiches+=("$f"); chemins+=("$racine/$f")
  done < "$tmp/liste.triee"
fi

documents=0
fautifs=0
for i in "${!chemins[@]}"; do
  chemin="${chemins[$i]}"
  nom="${affiches[$i]}"
  [ "$chemin" -ef "$racine/$CHARTE" ] && continue
  [ -r "$chemin" ] || { echo "controle impossible : fichier illisible : $nom" >&2; exit 2; }
  rc=0
  est_document "$chemin" || rc=$?
  [ "$rc" -le 1 ] || echec $LINENO
  if [ "$rc" -eq 1 ]; then
    [ "$lister" -eq 1 ] || printf '%s\n' "Fragment ignoré (ni \\documentclass ni \\begin{document}) : $nom"
    continue
  fi
  documents=$((documents + 1))
  if [ "$lister" -eq 1 ]; then
    printf '%s\n' "$nom"
  elif ! preambule "$chemin" "$nom" "$tmp/doc" "$noms"; then
    fautifs=$((fautifs + 1))
  elif ! comparer "$nom"; then
    fautifs=$((fautifs + 1))
  fi
done

[ "$lister" -eq 0 ] || exit 0
if [ "$documents" -eq 0 ]; then
  echo "Aucun document LaTeX à contrôler hors la charte."
elif [ "$fautifs" -gt 0 ]; then
  echo "Préambule différent de la charte : $fautifs document(s) sur $documents."
  exit 1
else
  echo "Préambules conformes à la charte : $documents document(s)."
fi
