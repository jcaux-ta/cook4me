-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.

-- Mise à jour 5 : plusieurs foyers, recettes partagées entre tous
-- - Chaque compte appartient à un foyer (table households). Menus, frigo, courses, tickets,
--   réglages, likes, épingles, « bof », masquées et notes perso sont propres à chaque foyer.
-- - Les recettes (plats) ajoutées par un foyer apparaissent chez tous les autres foyers.
--   L'app masque chez un foyer les plats qui contiennent un aliment qu'il évite (Réglages).
-- - Les gâteaux restent privés au foyer qui les a ajoutés.
-- - Seul le foyer qui a ajouté une recette peut la modifier ou la supprimer. Les recettes de
--   départ ne sont modifiables que par le foyer d'origine (edits_library).
-- Vos données actuelles sont rattachées à votre foyer : rien n'est perdu.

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
