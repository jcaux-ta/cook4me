-- =====================================================================
-- cook4me : schéma Supabase (Postgres)
-- À exécuter une fois dans Supabase > SQL Editor, puis seed.sql.
-- Les données sont communes au foyer : toute personne dont l'e-mail est
-- dans la table `members` voit et modifie tout. Personne d'autre.
-- =====================================================================


-- ---------------------------------------------------------------------
-- Membres du foyer (liste blanche d'e-mails)
-- ---------------------------------------------------------------------
create table if not exists members (
  email text primary key,
  display_name text,
  created_at timestamptz not null default now()
);

create or replace function is_member() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from members where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')));
$$;

-- ---------------------------------------------------------------------
-- Réglages (budget, coefficient de prix du magasin…)
-- ---------------------------------------------------------------------
create table if not exists settings (
  key text primary key,
  value jsonb not null,
  updated_at timestamptz not null default now()
);
insert into settings (key, value) values
  ('budget_target', '100'),       -- objectif de courses par semaine (€)
  ('budget_cap', '120'),          -- plafond strict (€)
  ('price_coefficient', '1'),     -- ajusté avec les tickets de caisse
  ('default_servings', '4')
on conflict (key) do nothing;

-- ---------------------------------------------------------------------
-- Ingrédients : prix estimé et format d'achat
-- unit : unité de base des quantités (g, ml ou piece)
-- price : €/kg si g, €/L si ml, €/pièce si piece
-- pack_size : taille du paquet acheté, dans l'unité de base (null = vrac)
-- ---------------------------------------------------------------------
create table if not exists ingredients (
  id text primary key,
  name text not null,
  aisle text not null default 'Divers',
  unit text not null check (unit in ('g', 'ml', 'piece')),
  price numeric,                     -- null = prix inconnu
  pack_size numeric,
  pack_label text,
  is_staple boolean not null default false,     -- produit de base (huile, sel, épices…)
  is_seasoning boolean not null default false,  -- augmente moins vite quand on change les portions
  plural_name text,
  piece_singular text,               -- ex. « gousse »
  piece_plural text,                 -- ex. « gousses »
  grams_per_cc numeric,              -- poids d'une cuillère à café (épices…)
  piece_weight numeric,              -- poids moyen d'une pièce (g) quand elle s'achète au poids
  -- Nutrition pour 100 g (100 ml si unit = ml), produit tel que pesé dans les fiches
  kcal numeric, protein_g numeric, carbs_g numeric, fat_g numeric, fiber_g numeric,
  unit_weight numeric,               -- g par pièce, pour la nutrition (boîtes : poids égoutté)
  food_group text,                   -- groupe d'aliments : volaille, legumineuse, legume…
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Recettes ET gâteaux (kind), même structure de fiche
-- ---------------------------------------------------------------------
create table if not exists recipes (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  kind text not null default 'recette' check (kind in ('recette', 'gateau')),
  title text not null,
  category text check (category in ('viande', 'poisson', 'vegetarien')), -- null pour les gâteaux
  family text,                       -- curry, gratin, pâtes… (pas deux d'affilée dans un menu)
  starch text,                       -- féculent principal : riz, pâtes, pommes de terre…
  seasons text[] not null default array['printemps', 'ete', 'automne', 'hiver'],
  servings integer not null default 4,          -- portions (recettes) ou parts (gâteaux)
  prep_min integer, cook_min integer, rest_min integer,
  lunchbox boolean not null default true,       -- se transporte en boîte à lunch
  reheats boolean not null default true,        -- se réchauffe bien
  vessel text,                       -- plat ou moule utilisé
  equipment text[] not null default '{}',  -- appareils nécessaires : four, mixeur…
  mold_size text,                    -- taille du moule (gâteaux)
  steps jsonb not null default '[]'::jsonb,     -- liste d'étapes (texte)
  notes text,                        -- nos notes perso
  tips text,                         -- astuces, variantes, conservation (fiches de départ)
  image_url text,
  source text,                       -- texte collé, lien, TheMealDB…
  liked boolean not null default false,         -- mis de côté
  disliked boolean not null default false,      -- « bof » : proposé moins souvent dans les menus
  pinned boolean not null default false,        -- imposé dans le prochain menu
  hidden boolean not null default false,        -- masqué : plus dans les listes ni les menus (récupérable)
  archived boolean not null default false,
  is_seed boolean not null default false,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
-- Colonnes ajoutées après la première version (sans effet si elles existent déjà)
alter table recipes add column if not exists disliked boolean not null default false;
alter table recipes add column if not exists hidden boolean not null default false;
alter table recipes add column if not exists equipment text[] not null default '{}';
alter table ingredients add column if not exists piece_weight numeric;
alter table ingredients add column if not exists kcal numeric;
alter table ingredients add column if not exists protein_g numeric;
alter table ingredients add column if not exists carbs_g numeric;
alter table ingredients add column if not exists fat_g numeric;
alter table ingredients add column if not exists fiber_g numeric;
alter table ingredients add column if not exists unit_weight numeric;
alter table ingredients add column if not exists food_group text;
alter table recipes add column if not exists tips text;

create index if not exists recipes_kind_idx on recipes (kind) where not archived;

create table if not exists recipe_ingredients (
  id uuid primary key default gen_random_uuid(),
  recipe_id uuid not null references recipes (id) on delete cascade,
  position integer not null default 0,
  ingredient_id text references ingredients (id) on update cascade on delete set null,
  name text,                         -- nom libre si l'ingrédient n'est pas au catalogue
  quantity numeric,                  -- null = quantité suffisante
  unit text,                         -- null = unité de l'ingrédient ; sinon cs, cc, pincee, qs, g, ml, piece
  note text
);
create index if not exists recipe_ingredients_recipe_idx on recipe_ingredients (recipe_id);

-- ---------------------------------------------------------------------
-- Étape 3 : frigo et placard virtuels
-- ---------------------------------------------------------------------
create table if not exists pantry_items (
  id uuid primary key default gen_random_uuid(),
  ingredient_id text references ingredients (id) on update cascade on delete cascade,
  name text,                         -- si hors catalogue
  quantity numeric,
  unit text,
  location text not null default 'frigo' check (location in ('frigo', 'placard', 'congelateur')),
  origin text not null default 'manuel' check (origin in ('manuel', 'reste_paquet')),  -- reste d'un paquet de la semaine d'avant
  expires_on date,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- Étape 4 : menus de la semaine
-- ---------------------------------------------------------------------
create table if not exists menus (
  id uuid primary key default gen_random_uuid(),
  week_start date not null unique,   -- lundi de la semaine
  cake_recipe_id uuid references recipes (id) on delete set null,
  no_cake boolean not null default false,
  cake_servings integer,
  estimated_cost numeric,            -- recettes + gâteau, hors invités
  guests_extra_cost numeric not null default 0,
  receipt_amount numeric,            -- montant réel du ticket (partie menu)
  status text not null default 'brouillon' check (status in ('brouillon', 'valide', 'termine')),
  created_at timestamptz not null default now()
);

create table if not exists menu_days (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid not null references menus (id) on delete cascade,
  day date not null,
  recipe_id uuid references recipes (id) on delete set null,
  servings integer not null default 4,
  guests integer not null default 0,
  include_leftovers boolean not null default true,  -- 2 portions pour le déjeuner du lendemain
  locked boolean not null default false,             -- imposé ou choisi à la main
  unique (menu_id, day)
);

-- ---------------------------------------------------------------------
-- Étape 5 : liste de courses
-- ---------------------------------------------------------------------
create table if not exists shopping_items (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid references menus (id) on delete cascade,
  ingredient_id text references ingredients (id) on update cascade on delete set null,
  name text,
  quantity numeric,                  -- besoin réel
  unit text,
  packs integer,                     -- nombre de paquets à acheter
  aisle text,
  estimated_cost numeric,
  off_menu boolean not null default false,   -- article hors menu (petit-déj, extras) : hors budget
  checked boolean not null default false,
  created_at timestamptz not null default now()
);

-- Historique des tickets pour le coefficient de prix
create table if not exists receipts (
  id uuid primary key default gen_random_uuid(),
  menu_id uuid references menus (id) on delete set null,
  estimated numeric not null,
  actual numeric not null,
  created_at timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- updated_at automatique
-- ---------------------------------------------------------------------
create or replace function touch_updated_at() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end; $$;

do $$ declare t text; begin
  foreach t in array array['recipes', 'ingredients', 'settings', 'pantry_items'] loop
    execute format('drop trigger if exists %I_touch on %I', t, t);
    execute format('create trigger %I_touch before update on %I for each row execute function touch_updated_at()', t, t);
  end loop;
end $$;

-- ---------------------------------------------------------------------
-- Sécurité : seules les personnes de `members` accèdent aux données
-- ---------------------------------------------------------------------
do $$ declare t text; begin
  foreach t in array array['settings', 'ingredients', 'recipes', 'recipe_ingredients', 'pantry_items',
                           'menus', 'menu_days', 'shopping_items', 'receipts'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "membres du foyer" on %I', t);
    execute format('create policy "membres du foyer" on %I for all to authenticated using (is_member()) with check (is_member())', t);
  end loop;
end $$;

alter table members enable row level security;
drop policy if exists "membres lisent les membres" on members;
create policy "membres lisent les membres" on members for select to authenticated using (is_member());

-- ---------------------------------------------------------------------
-- Photos des fiches (Supabase Storage, 1 Go gratuit)
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public) values ('photos', 'photos', true)
on conflict (id) do nothing;

drop policy if exists "membres envoient des photos" on storage.objects;
create policy "membres envoient des photos" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and is_member());
drop policy if exists "membres modifient des photos" on storage.objects;
create policy "membres modifient des photos" on storage.objects for update to authenticated
  using (bucket_id = 'photos' and is_member());
drop policy if exists "membres suppriment des photos" on storage.objects;
create policy "membres suppriment des photos" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and is_member());

-- ---------------------------------------------------------------------
-- Droits d'accès pour l'app (les nouveaux projets Supabase ne les donnent
-- plus automatiquement). Les règles « membres du foyer » ci-dessus filtrent
-- toujours ce que chacun voit : un compte hors `members` ne voit rien.
-- ---------------------------------------------------------------------
grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant execute on function is_member() to authenticated;
