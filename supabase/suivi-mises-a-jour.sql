-- Suivi des mises à jour appliquées automatiquement (voir .github/workflows/mises-a-jour-supabase.yml).
-- Schéma à part : il n'est pas exposé par l'API Supabase, l'app n'y a pas accès.
create schema if not exists deploiement;
revoke all on schema deploiement from public, anon, authenticated;

create table if not exists deploiement.mises_a_jour (
  numero int primary key,
  fichier text not null,
  appliquee_le timestamptz not null default now()
);

-- Les mises à jour 2 à 6 avaient déjà été collées à la main dans SQL Editor avant ce suivi.
insert into deploiement.mises_a_jour (numero, fichier, appliquee_le) values
  (2, 'mise-a-jour-2.sql', '2026-12-12'),
  (3, 'mise-a-jour-3.sql', '2026-12-12'),
  (4, 'mise-a-jour-4.sql', '2026-12-12'),
  (5, 'mise-a-jour-5.sql', '2026-12-18'),
  (6, 'mise-a-jour-6.sql', '2026-12-18')
on conflict (numero) do nothing;
