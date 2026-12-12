-- Mise à jour 2 : boutons « Bof » et « Masquer », onglet Gâteaux, droits d'accès,
-- et retrait du quinoa, des risottos et des endives des recettes de départ.

alter table recipes add column if not exists disliked boolean not null default false;
alter table recipes add column if not exists hidden boolean not null default false;

grant usage on schema public to authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant execute on function is_member() to authenticated;

-- Recettes de départ retirées (les recettes au quinoa reviennent au boulgour, plus bas)
delete from recipes where is_seed and slug in (
  'risotto-au-poulet-et-aux-champignons', 'endives-au-jambon-gratinees',
  'risotto-aux-crevettes-et-petits-pois', 'risotto-aux-champignons', 'risotto-a-la-courge-butternut',
  'bol-de-quinoa-au-saumon-epinards-et-citron', 'butternut-rotie-quinoa-et-feta',
  'bol-de-quinoa-pois-chiches-rotis-et-legumes');
delete from ingredients where id in ('quinoa', 'endive');
update ingredients set name = 'Riz rond (paella)' where id = 'riz-rond';
