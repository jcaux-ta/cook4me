-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.

-- Mise à jour 3 : appareils de cuisine
-- Chaque recette indique les appareils dont elle a besoin (four, mixeur…).
-- Les réglages gardent la liste de ce que vous avez (clé « equipment ») : le menu ne propose que ce qui est faisable.
alter table recipes add column if not exists equipment text[] not null default '{}';

-- Appareils nécessaires pour les recettes de départ
begin;
update recipes set equipment = array['four']::text[] where slug = 'cuisses-de-poulet-roties-pommes-de-terre-et-carottes' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'hachis-parmentier' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'lasagnes-a-la-bolognaise' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'tartiflette' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-pates-au-jambon' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'quiche-lorraine-sans-creme' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-courgettes-au-boeuf-hache' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'moussaka-sans-lactose' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'poulet-au-citron-et-au-thym-boulgour' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'cassoulet-express' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'parmentier-de-patate-douce-au-poulet' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'parmentier-de-colin' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'saumon-au-four-pommes-de-terre-et-haricots-verts' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'quiche-thon-tomate-et-moutarde' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'lasagnes-saumon-et-epinards' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-poisson-aux-poireaux' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'galettes-de-thon-et-pommes-de-terre' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'saumon-en-papillote-et-boulgour-aux-legumes' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-courgettes-au-thon' and is_seed and equipment = '{}';
update recipes set equipment = array['mixeur']::text[] where slug = 'boulettes-de-poisson-sauce-tomate-et-semoule' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'cabillaud-au-paprika-fume-et-pommes-de-terre-roties' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'lasagnes-aux-legumes-du-soleil' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-dauphinois-et-salade-de-lentilles' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'quiche-aux-poireaux-et-au-chevre' and is_seed and equipment = '{}';
update recipes set equipment = array['mixeur']::text[] where slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'moussaka-vegetarienne-aux-lentilles' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gnocchis-gratines-tomate-mozzarella' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'frittata-de-courgettes-a-la-feta-et-boulgour' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-chou-fleur-et-pommes-de-terre' and is_seed and equipment = '{}';
update recipes set equipment = array['four', 'mixeur']::text[] where slug = 'falafels-au-four-et-semoule-aux-herbes' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'parmentier-vegetarien-aux-lentilles' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'lasagnes-epinards-et-chevre' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'tarte-a-la-tomate-moutarde-et-lentilles' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'butternut-rotie-boulgour-et-feta' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'cassoulet-vegetarien' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'bol-de-boulgour-pois-chiches-rotis-et-legumes' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'gratin-de-patates-douces-et-epinards' and is_seed and equipment = '{}';
update recipes set equipment = array['four']::text[] where slug = 'quiche-sans-pate-au-brocoli' and is_seed and equipment = '{}';
commit;
