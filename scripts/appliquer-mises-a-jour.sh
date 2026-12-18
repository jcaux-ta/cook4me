#!/usr/bin/env bash
# Applique dans la base Supabase les fichiers supabase/mise-a-jour-N.sql pas encore passés,
# dans l'ordre des numéros, et note chacun dans deploiement.mises_a_jour.
# Variables : SUPABASE_DB_PASSWORD (obligatoire), SUPABASE_PROJECT_REF, SUPABASE_REGION,
# SUPABASE_DB_HOST (facultatif : impose l'hôte du pooler), DRY_RUN=1 pour seulement lister.
set -euo pipefail

: "${SUPABASE_DB_PASSWORD:?Secret SUPABASE_DB_PASSWORD manquant : à ajouter dans GitHub > Settings > Secrets and variables > Actions}"
REF="${SUPABASE_PROJECT_REF:-yoelvayfyxcwuxygjtnx}"
REGION="${SUPABASE_REGION:-eu-central-1}"
DIR="$(cd "$(dirname "$0")/../supabase" && pwd)"

export PGPASSWORD="$SUPABASE_DB_PASSWORD" PGUSER="postgres.$REF" PGDATABASE=postgres PGPORT=5432 PGSSLMODE=require
export PGCONNECT_TIMEOUT=15 PGAPPNAME=cook4me-deploiement

# Pooler Supabase en mode session (IPv4, compatible GitHub Actions). Selon l'âge du projet,
# l'hôte est aws-0 ou aws-1 : on essaie les deux.
if [ -n "${SUPABASE_DB_HOST:-}" ]; then
  export PGHOST="$SUPABASE_DB_HOST"
else
  for h in "aws-1-$REGION.pooler.supabase.com" "aws-0-$REGION.pooler.supabase.com"; do
    if PGHOST="$h" psql -XAtqc 'select 1' >/dev/null 2>&1; then export PGHOST="$h"; break; fi
  done
  if [ -z "${PGHOST:-}" ]; then
    echo "Connexion impossible à la base. Vérifier le mot de passe dans le secret SUPABASE_DB_PASSWORD." >&2
    PGHOST="aws-1-$REGION.pooler.supabase.com" psql -XAtqc 'select 1' || true
    exit 1
  fi
fi
echo "Connecté via $PGHOST"

PSQL=(psql -X -v ON_ERROR_STOP=1 --quiet)
"${PSQL[@]}" -f "$DIR/suivi-mises-a-jour.sql"

appliquees=" $("${PSQL[@]}" -At -c 'select string_agg(numero::text, $$ $$) from deploiement.mises_a_jour') "

a_faire=0
for b in $(cd "$DIR" && ls mise-a-jour-*.sql | sort -V); do
  f="$DIR/$b"; n="${b%.sql}"; n="${n##*-}"
  [[ "$n" =~ ^[0-9]+$ ]] || continue
  if [[ "$appliquees" == *" $n "* ]]; then echo "Mise à jour $n : déjà appliquée"; continue; fi
  a_faire=$((a_faire + 1))
  if [ "${DRY_RUN:-}" = 1 ]; then echo "Mise à jour $n : à appliquer"; continue; fi
  echo "Mise à jour $n : application de $(basename "$f")…"
  "${PSQL[@]}" -f "$f"
  "${PSQL[@]}" -c "insert into deploiement.mises_a_jour (numero, fichier) values ($n, '$(basename "$f")') on conflict (numero) do nothing"
  echo "Mise à jour $n : appliquée"
done
[ "$a_faire" -gt 0 ] || echo "Rien de nouveau à appliquer."
