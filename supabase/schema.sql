-- =====================================================================
-- cook4me : schéma Supabase (Postgres)
-- À exécuter une fois dans Supabase > SQL Editor, puis seed.sql.
-- Chaque compte (e-mail de la table `members`) appartient à un foyer. Menus, frigo, courses,
-- réglages et likes sont propres au foyer ; les plats ajoutés sont partagés entre tous les foyers.
-- Personne hors de `members` ne voit rien.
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
-- Clés : budget_target, budget_cap, price_coefficient, default_servings, equipment, avoided_foods…
-- Valeurs par défaut dans l'app (DEFAULT_SETTINGS) : une ligne n'existe qu'une fois le réglage modifié.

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
  skipped boolean not null default false,            -- repas sauté (restaurant, amis) : hors courses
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
  -- Catalogue d'ingrédients commun à tous. Les autres tables : voir « Plusieurs foyers » plus bas.
  foreach t in array array['ingredients'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "membres du foyer" on %I', t);
    execute format('create policy "membres du foyer" on %I for all to authenticated using (is_member()) with check (is_member())', t);
  end loop;
end $$;

alter table members enable row level security;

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

-- =====================================================================
-- Plusieurs foyers et recettes partagées (identique à mise-a-jour-5.sql)
-- =====================================================================
begin;

-- ---------------------------------------------------------------------
-- Foyers
-- ---------------------------------------------------------------------
create table if not exists households (
  id uuid primary key default gen_random_uuid(),
  name text not null default 'Mon foyer',
  edits_library boolean not null default false,  -- peut modifier les recettes de départ
  created_at timestamptz not null default now()
);

alter table members add column if not exists household_id uuid references households (id) on delete set null;

-- Les comptes existants forment le premier foyer (celui d'origine, qui garde la main sur les recettes de départ).
do $$ declare h uuid; begin
  select id into h from households order by created_at limit 1;
  if h is null then
    insert into households (name, edits_library) values ('Foyer 1', true) returning id into h;
  end if;
  update members set household_id = h where household_id is null;
end $$;

create or replace function my_household() returns uuid
language sql stable security definer set search_path = public as $$
  select household_id from members where lower(email) = lower(coalesce(auth.jwt() ->> 'email', '')) limit 1;
$$;

create or replace function can_edit_recipe(owner uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select is_member() and (
    owner = my_household()
    or (owner is null and coalesce((select edits_library from households where id = my_household()), false))
  );
$$;

-- ---------------------------------------------------------------------
-- Données propres à chaque foyer : colonne household_id
-- ---------------------------------------------------------------------
do $$ declare t text; h uuid; begin
  select id into h from households order by created_at limit 1;
  foreach t in array array['settings', 'pantry_items', 'menus', 'menu_days', 'shopping_items', 'receipts'] loop
    execute format('alter table %I add column if not exists household_id uuid references households (id) on delete cascade', t);
    execute format('update %I set household_id = $1 where household_id is null', t) using h;
    execute format('alter table %I alter column household_id set default my_household()', t);
    execute format('alter table %I alter column household_id set not null', t);
  end loop;
end $$;

-- Un réglage par foyer (et non plus un seul pour toute la base)
do $$ begin
  if exists (select 1 from information_schema.key_column_usage
             where table_schema = 'public' and table_name = 'settings' and constraint_name = 'settings_pkey'
             group by constraint_name having count(*) = 1) then
    alter table settings drop constraint settings_pkey;
    alter table settings add primary key (household_id, key);
  end if;
end $$;

-- Un menu par semaine et par foyer
alter table menus drop constraint if exists menus_week_start_key;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'menus_household_week_key') then
    alter table menus add constraint menus_household_week_key unique (household_id, week_start);
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Recettes : un propriétaire (null = recette de départ)
-- ---------------------------------------------------------------------
alter table recipes add column if not exists household_id uuid references households (id) on delete set null;
do $$ declare h uuid; begin
  select id into h from households order by created_at limit 1;
  update recipes set household_id = h where household_id is null and not is_seed;
end $$;
alter table recipes alter column household_id set default my_household();
create index if not exists recipes_household_idx on recipes (household_id);

-- Likes, épingles, « bof », masquées et notes : par foyer
create table if not exists recipe_flags (
  household_id uuid not null default my_household() references households (id) on delete cascade,
  recipe_id uuid not null references recipes (id) on delete cascade,
  liked boolean not null default false,
  disliked boolean not null default false,
  pinned boolean not null default false,
  hidden boolean not null default false,
  notes text,
  updated_at timestamptz not null default now(),
  primary key (household_id, recipe_id)
);

-- Reprise des likes et notes existants pour le premier foyer, puis on vide les notes de la
-- table partagée (elles ne doivent pas apparaître chez les autres foyers).
do $$ declare h uuid; begin
  select id into h from households order by created_at limit 1;
  insert into recipe_flags (household_id, recipe_id, liked, disliked, pinned, hidden, notes)
  select h, id, liked, disliked, pinned, hidden, notes from recipes
  where liked or disliked or pinned or hidden or notes is not null
  on conflict (household_id, recipe_id) do nothing;
  update recipes set notes = null, liked = false, disliked = false, pinned = false, hidden = false
  where notes is not null or liked or disliked or pinned or hidden;
end $$;

drop trigger if exists recipe_flags_touch on recipe_flags;
create trigger recipe_flags_touch before update on recipe_flags for each row execute function touch_updated_at();

-- ---------------------------------------------------------------------
-- Règles d'accès
-- ---------------------------------------------------------------------
do $$ declare t text; begin
  foreach t in array array['settings', 'pantry_items', 'menus', 'menu_days', 'shopping_items', 'receipts', 'recipe_flags'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "membres du foyer" on %I', t);
    execute format('create policy "membres du foyer" on %I for all to authenticated using (is_member() and household_id = my_household()) with check (is_member() and household_id = my_household())', t);
  end loop;
end $$;

-- Recettes : on voit les recettes de départ, les siennes, et les plats des autres foyers
-- (pas leurs gâteaux ni leurs fiches supprimées).
drop policy if exists "membres du foyer" on recipes;
drop policy if exists "recettes visibles" on recipes;
drop policy if exists "recettes ajoutées" on recipes;
drop policy if exists "recettes modifiées" on recipes;
drop policy if exists "recettes supprimées" on recipes;
create policy "recettes visibles" on recipes for select to authenticated using (
  is_member() and (household_id is null or household_id = my_household() or (kind = 'recette' and not archived)));
create policy "recettes ajoutées" on recipes for insert to authenticated
  with check (is_member() and household_id = my_household());
create policy "recettes modifiées" on recipes for update to authenticated
  using (can_edit_recipe(household_id)) with check (can_edit_recipe(household_id));
create policy "recettes supprimées" on recipes for delete to authenticated using (can_edit_recipe(household_id));

drop policy if exists "membres du foyer" on recipe_ingredients;
drop policy if exists "ingrédients visibles" on recipe_ingredients;
drop policy if exists "ingrédients modifiés" on recipe_ingredients;
create policy "ingrédients visibles" on recipe_ingredients for select to authenticated
  using (exists (select 1 from recipes r where r.id = recipe_id));
create policy "ingrédients modifiés" on recipe_ingredients for all to authenticated
  using (exists (select 1 from recipes r where r.id = recipe_id and can_edit_recipe(r.household_id)))
  with check (exists (select 1 from recipes r where r.id = recipe_id and can_edit_recipe(r.household_id)));

-- Foyers et membres : chacun ne voit que le sien
alter table households enable row level security;
drop policy if exists "son foyer" on households;
create policy "son foyer" on households for select to authenticated using (id = my_household());

drop policy if exists "membres lisent les membres" on members;
create policy "membres lisent les membres" on members for select to authenticated
  using (is_member() and household_id = my_household());

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant execute on function is_member() to authenticated;
grant execute on function my_household() to authenticated;
grant execute on function can_edit_recipe(uuid) to authenticated;

commit;
