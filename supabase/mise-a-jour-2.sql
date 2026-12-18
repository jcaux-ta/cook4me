-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.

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

-- Données de départ cook4me : 246 ingrédients et 102 recettes.
-- Généré par scripts/build-seed.mjs. À exécuter après schema.sql. Peut être relancé sans doublon.

begin;

insert into ingredients (id, name, aisle, unit, price, pack_size, pack_label, is_staple, is_seasoning, plural_name, piece_singular, piece_plural, grams_per_cc) values
  ('poulet-filet', 'Filets de poulet', 'Boucherie et volaille', 'g', 11.5, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('poulet-cuisse', 'Cuisses de poulet', 'Boucherie et volaille', 'g', 6.5, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('poulet-haut-cuisse', 'Hauts de cuisse de poulet', 'Boucherie et volaille', 'g', 8, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('dinde-escalope', 'Escalopes de dinde', 'Boucherie et volaille', 'g', 12, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('boeuf-hache', 'Bœuf haché 5 %', 'Boucherie et volaille', 'g', 12.5, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('boeuf-braiser', 'Bœuf à braiser (paleron, macreuse)', 'Boucherie et volaille', 'g', 15, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('boeuf-emince', 'Bœuf émincé', 'Boucherie et volaille', 'g', 17, 400, 'barquette de 400 g', false, false, null, null, null, null),
  ('veau-blanquette', 'Veau pour blanquette', 'Boucherie et volaille', 'g', 17, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('agneau-epaule', 'Épaule d’agneau en morceaux', 'Boucherie et volaille', 'g', 16, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('porc-echine', 'Échine de porc', 'Boucherie et volaille', 'g', 9, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('porc-filet-mignon', 'Filet mignon de porc', 'Boucherie et volaille', 'g', 14, 500, 'pièce d’environ 500 g', false, false, null, null, null, null),
  ('porc-emince', 'Émincé de porc', 'Boucherie et volaille', 'g', 10, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('saucisse-toulouse', 'Saucisses de Toulouse', 'Boucherie et volaille', 'g', 9, 600, 'barquette de 6 (600 g)', false, false, null, null, null, null),
  ('saucisse-morteau', 'Saucisse de Morteau', 'Boucherie et volaille', 'g', 15, 350, 'pièce de 350 g', false, false, null, null, null, null),
  ('lardons', 'Lardons fumés', 'Boucherie et volaille', 'g', 11, 200, 'barquette de 2 × 100 g', false, false, null, null, null, null),
  ('chorizo', 'Chorizo doux', 'Boucherie et volaille', 'g', 15, 250, 'pièce de 250 g', false, false, null, null, null, null),
  ('jambon-blanc', 'Jambon blanc', 'Boucherie et volaille', 'g', 14, 240, 'paquet de 6 tranches (240 g)', false, false, null, null, null, null),
  ('canard-confit', 'Cuisses de canard confites', 'Boucherie et volaille', 'piece', 3.5, 4, 'boîte de 4 cuisses', false, false, 'Cuisses de canard confites', 'cuisse', 'cuisses', null),
  ('poulet-pilon', 'Pilons de poulet', 'Boucherie et volaille', 'g', 6.5, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('canard-magret', 'Magret de canard', 'Boucherie et volaille', 'g', 22, 400, 'pièce d’environ 400 g', false, false, null, null, null, null),
  ('lapin-cuisse', 'Cuisses de lapin', 'Boucherie et volaille', 'g', 14, 600, 'barquette de 4 cuisses (600 g)', false, false, null, null, null, null),
  ('boeuf-hache-15', 'Bœuf haché 15 %', 'Boucherie et volaille', 'g', 10.5, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('boeuf-joue', 'Joues de bœuf', 'Boucherie et volaille', 'g', 16, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('boeuf-steak', 'Pavés de bœuf (rumsteck)', 'Boucherie et volaille', 'g', 24, 500, 'barquette de 4 pavés (500 g)', false, false, null, null, null, null),
  ('agneau-hache', 'Agneau haché', 'Boucherie et volaille', 'g', 17, 400, 'barquette de 400 g', false, false, null, null, null, null),
  ('porc-cote', 'Côtes de porc', 'Boucherie et volaille', 'g', 9.5, 800, 'barquette de 4 (800 g)', false, false, null, null, null, null),
  ('porc-travers', 'Travers de porc', 'Boucherie et volaille', 'g', 9, 1000, 'barquette de 1 kg', false, false, null, null, null, null),
  ('chair-saucisse', 'Chair à saucisse', 'Boucherie et volaille', 'g', 10, 400, 'barquette de 400 g', false, false, null, null, null, null),
  ('merguez', 'Merguez', 'Boucherie et volaille', 'g', 11, 400, 'barquette de 8 (400 g)', false, false, null, null, null, null),
  ('jambon-cru', 'Jambon cru', 'Boucherie et volaille', 'g', 26, 120, 'paquet de 6 tranches (120 g)', false, false, null, null, null, null),
  ('colin', 'Filets de colin d’Alaska (surgelés)', 'Surgelés', 'g', 9, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('cabillaud', 'Dos de cabillaud (surgelé)', 'Surgelés', 'g', 17, 600, 'sachet de 600 g', false, false, null, null, null, null),
  ('saumon', 'Pavés de saumon (surgelés)', 'Surgelés', 'g', 19, 500, 'sachet de 4 pavés (500 g)', false, false, null, null, null, null),
  ('crevettes', 'Crevettes décortiquées cuites (surgelées)', 'Surgelés', 'g', 18, 400, 'sachet de 400 g', false, false, null, null, null, null),
  ('thon-boite', 'Thon au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 140 g égouttés', false, false, null, 'boîte', 'boîtes', null),
  ('sardines-boite', 'Sardines à l’huile d’olive', 'Conserves et bocaux', 'piece', 1.6, 1, 'boîte de 135 g', false, false, null, 'boîte', 'boîtes', null),
  ('lieu-noir', 'Filets de lieu noir (surgelés)', 'Surgelés', 'g', 10, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('merlu', 'Filets de merlu (surgelés)', 'Surgelés', 'g', 12, 800, 'sachet de 800 g', false, false, null, null, null, null),
  ('haddock', 'Haddock (églefin fumé)', 'Poissonnerie', 'g', 24, 250, 'barquette de 250 g', false, false, null, null, null, null),
  ('saumon-fume', 'Saumon fumé', 'Poissonnerie', 'g', 35, 120, 'paquet de 4 tranches (120 g)', false, false, null, null, null, null),
  ('truite', 'Pavés de truite', 'Poissonnerie', 'g', 24, 250, 'barquette de 2 pavés (250 g)', false, false, null, null, null, null),
  ('maquereau', 'Filets de maquereau frais', 'Poissonnerie', 'g', 15, 400, 'barquette de 4 filets (400 g)', false, false, null, null, null, null),
  ('crevettes-crues', 'Crevettes crues décortiquées (surgelées)', 'Surgelés', 'g', 20, 400, 'sachet de 400 g', false, false, null, null, null, null),
  ('moules', 'Moules de bouchot', 'Poissonnerie', 'g', 5.5, 1000, 'filet de 1 kg', false, false, null, null, null, null),
  ('encornet', 'Anneaux d’encornet (surgelés)', 'Surgelés', 'g', 12, 500, 'sachet de 500 g', false, false, null, null, null, null),
  ('maquereau-boite', 'Filets de maquereau au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 169 g', false, false, null, 'boîte', 'boîtes', null),
  ('oignon', 'Oignon', 'Fruits et légumes', 'piece', 0.2, 8, 'filet de 1 kg', false, false, 'Oignons', null, null, null),
  ('oignon-rouge', 'Oignon rouge', 'Fruits et légumes', 'piece', 0.3, 4, 'filet de 500 g', false, false, 'Oignons rouges', null, null, null),
  ('echalote', 'Échalote', 'Fruits et légumes', 'piece', 0.2, 12, 'filet de 500 g', false, false, 'Échalotes', null, null, null),
  ('oignon-nouveau', 'Oignon nouveau (cébette)', 'Fruits et légumes', 'piece', 0.4, 5, 'botte de 5', false, false, 'Oignons nouveaux', null, null, null),
  ('ail', 'Ail', 'Fruits et légumes', 'piece', 0.07, 30, 'filet de 3 têtes', false, false, null, 'gousse', 'gousses', null),
  ('gingembre', 'Gingembre frais', 'Fruits et légumes', 'g', 8, null, 'au poids', false, false, null, null, null, null),
  ('citronnelle', 'Citronnelle', 'Fruits et légumes', 'piece', 0.8, 1, 'tige', false, false, null, 'tige', 'tiges', null),
  ('carotte', 'Carottes', 'Fruits et légumes', 'g', 1.4, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('pomme-de-terre', 'Pommes de terre', 'Fruits et légumes', 'g', 1.4, 2500, 'filet de 2,5 kg', false, false, null, null, null, null),
  ('patate-douce', 'Patates douces', 'Fruits et légumes', 'g', 3, null, 'au poids', false, false, null, null, null, null),
  ('courgette', 'Courgettes', 'Fruits et légumes', 'g', 2.8, null, 'au poids', false, false, null, null, null, null),
  ('aubergine', 'Aubergines', 'Fruits et légumes', 'g', 3.5, null, 'au poids', false, false, null, null, null, null),
  ('tomate', 'Tomates', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null),
  ('tomate-cerise', 'Tomates cerises', 'Fruits et légumes', 'g', 7, 250, 'barquette de 250 g', false, false, null, null, null, null),
  ('champignon', 'Champignons de Paris', 'Fruits et légumes', 'g', 5, 500, 'barquette de 500 g', false, false, null, null, null, null),
  ('brocoli', 'Brocoli', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null),
  ('chou-fleur', 'Chou-fleur', 'Fruits et légumes', 'piece', 2.5, 1, 'pièce', false, false, 'Choux-fleurs', null, null, null),
  ('chou-vert', 'Chou vert frisé', 'Fruits et légumes', 'piece', 2.2, 1, 'pièce', false, false, 'Choux verts', null, null, null),
  ('chou-rouge', 'Chou rouge', 'Fruits et légumes', 'piece', 1.8, 1, 'pièce', false, false, 'Choux rouges', null, null, null),
  ('chou-chinois', 'Chou chinois', 'Fruits et légumes', 'piece', 2, 1, 'pièce', false, false, 'Choux chinois', null, null, null),
  ('pak-choi', 'Pak choï', 'Fruits et légumes', 'piece', 1.2, 1, 'pièce', false, false, 'Pak choïs', null, null, null),
  ('poireau', 'Poireau', 'Fruits et légumes', 'piece', 0.8, 3, 'botte de 3', false, false, 'Poireaux', null, null, null),
  ('butternut', 'Courge butternut', 'Fruits et légumes', 'g', 2.2, null, 'au poids', false, false, null, null, null, null),
  ('potimarron', 'Potimarron', 'Fruits et légumes', 'g', 2.6, null, 'au poids', false, false, null, null, null, null),
  ('navet', 'Navets', 'Fruits et légumes', 'g', 2.5, null, 'au poids', false, false, null, null, null, null),
  ('panais', 'Panais', 'Fruits et légumes', 'g', 3.5, null, 'au poids', false, false, null, null, null, null),
  ('celeri-rave', 'Céleri-rave', 'Fruits et légumes', 'g', 3, null, 'au poids', false, false, null, null, null, null),
  ('topinambour', 'Topinambours', 'Fruits et légumes', 'g', 4.5, null, 'au poids', false, false, null, null, null, null),
  ('betterave', 'Betteraves cuites', 'Fruits et légumes', 'g', 3, 500, 'sachet de 500 g', false, false, null, null, null, null),
  ('blettes', 'Blettes', 'Fruits et légumes', 'g', 4.5, null, 'au poids', false, false, null, null, null, null),
  ('asperge', 'Asperges vertes', 'Fruits et légumes', 'g', 12, 500, 'botte de 500 g', false, false, null, null, null, null),
  ('radis', 'Radis', 'Fruits et légumes', 'piece', 1.3, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('concombre', 'Concombre', 'Fruits et légumes', 'piece', 0.9, 1, 'pièce', false, false, 'Concombres', null, null, null),
  ('salade', 'Salade (laitue, batavia)', 'Fruits et légumes', 'piece', 1.1, 1, 'pièce', false, false, 'Salades', null, null, null),
  ('roquette', 'Roquette', 'Fruits et légumes', 'g', 13, 125, 'sachet de 125 g', false, false, null, null, null, null),
  ('germes-soja', 'Pousses de soja (haricot mungo)', 'Fruits et légumes', 'g', 6, 250, 'barquette de 250 g', false, false, null, null, null, null),
  ('avocat', 'Avocat', 'Fruits et légumes', 'piece', 1, 1, 'pièce', false, false, 'Avocats', null, null, null),
  ('mangue', 'Mangue', 'Fruits et légumes', 'piece', 1.8, 1, 'pièce', false, false, 'Mangues', null, null, null),
  ('ananas', 'Ananas', 'Fruits et légumes', 'piece', 2.5, 1, 'pièce', false, false, 'Ananas', null, null, null),
  ('celeri', 'Céleri branche', 'Fruits et légumes', 'piece', 0.25, 8, 'pied de céleri', false, false, null, 'branche', 'branches', null),
  ('fenouil', 'Fenouil', 'Fruits et légumes', 'piece', 1.3, 1, 'pièce', false, false, 'Fenouils', null, null, null),
  ('epinards-frais', 'Pousses d’épinards', 'Fruits et légumes', 'g', 10, 200, 'sachet de 200 g', false, false, null, null, null, null),
  ('citron', 'Citron', 'Fruits et légumes', 'piece', 0.5, 1, 'pièce', false, false, 'Citrons', null, null, null),
  ('citron-vert', 'Citron vert', 'Fruits et légumes', 'piece', 0.45, 1, 'pièce', false, false, 'Citrons verts', null, null, null),
  ('pomme', 'Pomme', 'Fruits et légumes', 'piece', 0.4, 1, 'pièce', false, false, 'Pommes', null, null, null),
  ('persil', 'Persil plat', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('coriandre', 'Coriandre fraîche', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('basilic', 'Basilic frais', 'Fruits et légumes', 'piece', 1.5, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('ciboulette', 'Ciboulette', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('menthe', 'Menthe fraîche', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('aneth', 'Aneth', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null),
  ('epinards-surgeles', 'Épinards hachés (surgelés)', 'Surgelés', 'g', 3, 750, 'sachet de 750 g', false, false, null, null, null, null),
  ('haricots-verts', 'Haricots verts (surgelés)', 'Surgelés', 'g', 3, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('petits-pois', 'Petits pois (surgelés)', 'Surgelés', 'g', 2.8, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('poelee-asiatique', 'Mélange de légumes pour wok (surgelé)', 'Surgelés', 'g', 3.5, 750, 'sachet de 750 g', false, false, null, null, null, null),
  ('chou-bruxelles', 'Choux de Bruxelles (surgelés)', 'Surgelés', 'g', 3.5, 1000, 'sachet de 1 kg', false, false, null, null, null, null),
  ('feves', 'Fèves pelées (surgelées)', 'Surgelés', 'g', 6, 600, 'sachet de 600 g', false, false, null, null, null, null),
  ('edamame', 'Edamame écossés (surgelés)', 'Surgelés', 'g', 9, 400, 'sachet de 400 g', false, false, null, null, null, null),
  ('oeuf', 'Œuf', 'Crèmerie et fromages', 'piece', 0.32, 6, 'boîte de 6', false, false, 'Œufs', null, null, null),
  ('lait-sans-lactose', 'Lait sans lactose', 'Crèmerie et fromages', 'ml', 1.2, 1000, 'brique de 1 L', false, false, null, null, null, null),
  ('creme-riz', 'Crème de riz (cuisine)', 'Crèmerie et fromages', 'ml', 8, 200, 'brique de 20 cl', false, false, null, null, null, null),
  ('soja-nature', 'Spécialité végétale au soja nature', 'Crèmerie et fromages', 'g', 4.5, 400, 'pot de 400 g', false, false, null, null, null, null),
  ('emmental', 'Emmental râpé', 'Crèmerie et fromages', 'g', 10, 200, 'sachet de 200 g', false, false, null, null, null, null),
  ('parmesan', 'Parmesan râpé', 'Crèmerie et fromages', 'g', 22, 100, 'sachet de 100 g', false, false, null, null, null, null),
  ('comte', 'Comté râpé', 'Crèmerie et fromages', 'g', 19, 150, 'sachet de 150 g', false, false, null, null, null, null),
  ('mozzarella', 'Mozzarella', 'Crèmerie et fromages', 'g', 8, 125, 'boule de 125 g', false, false, null, null, null, null),
  ('feta', 'Feta', 'Crèmerie et fromages', 'g', 12, 200, 'bloc de 200 g', false, false, null, null, null, null),
  ('chevre', 'Bûche de chèvre', 'Crèmerie et fromages', 'g', 12, 180, 'bûche de 180 g', false, false, null, null, null, null),
  ('reblochon', 'Reblochon', 'Crèmerie et fromages', 'g', 15, 450, 'pièce de 450 g', false, false, null, null, null, null),
  ('halloumi', 'Halloumi', 'Crèmerie et fromages', 'g', 18, 225, 'bloc de 225 g', false, false, null, null, null, null),
  ('cheddar', 'Cheddar', 'Crèmerie et fromages', 'g', 15, 200, 'bloc de 200 g', false, false, null, null, null, null),
  ('bleu', 'Bleu d’Auvergne', 'Crèmerie et fromages', 'g', 15, 150, 'portion de 150 g', false, false, null, null, null, null),
  ('raclette', 'Fromage à raclette', 'Crèmerie et fromages', 'g', 16, 400, 'barquette de 400 g', false, false, null, null, null, null),
  ('tofu', 'Tofu nature ferme', 'Crèmerie et fromages', 'g', 8, 400, 'paquet de 2 × 200 g', false, false, null, null, null, null),
  ('tofu-fume', 'Tofu fumé', 'Crèmerie et fromages', 'g', 12, 200, 'paquet de 200 g', false, false, null, null, null, null),
  ('tempeh', 'Tempeh', 'Crèmerie et fromages', 'g', 25, 200, 'paquet de 200 g', false, false, null, null, null, null),
  ('pate-brisee', 'Pâte brisée (sans beurre)', 'Crèmerie et fromages', 'piece', 1.4, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null),
  ('pate-feuilletee', 'Pâte feuilletée (sans beurre)', 'Crèmerie et fromages', 'piece', 1.5, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null),
  ('pate-pizza', 'Pâte à pizza', 'Crèmerie et fromages', 'piece', 2, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null),
  ('tortilla', 'Tortillas de blé', 'Épicerie salée', 'piece', 0.3, 8, 'paquet de 8', false, false, 'Tortillas de blé', 'tortilla', 'tortillas', null),
  ('pain-pita', 'Pains pita', 'Épicerie salée', 'piece', 0.35, 6, 'paquet de 6', false, false, null, 'pain', 'pains', null),
  ('pain-campagne', 'Pain de campagne', 'Épicerie salée', 'g', 5, 500, 'boule de 500 g', false, false, null, null, null, null),
  ('galette-sarrasin', 'Galettes de sarrasin', 'Crèmerie et fromages', 'piece', 0.4, 6, 'paquet de 6', false, false, null, 'galette', 'galettes', null),
  ('pates', 'Pâtes courtes (penne, fusilli…)', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('pates-completes', 'Pâtes complètes', 'Épicerie salée', 'g', 2.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('orzo', 'Orzo (pâtes en forme de riz)', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('spaghetti', 'Spaghetti', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('tagliatelles', 'Tagliatelles', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('coquillettes', 'Coquillettes', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('lasagnes', 'Feuilles de lasagnes', 'Épicerie salée', 'g', 3.2, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('nouilles', 'Nouilles chinoises aux œufs', 'Épicerie salée', 'g', 5, 250, 'paquet de 250 g', false, false, null, null, null, null),
  ('nouilles-riz', 'Nouilles de riz', 'Épicerie salée', 'g', 6, 400, 'paquet de 400 g', false, false, null, null, null, null),
  ('udon', 'Nouilles udon précuites', 'Épicerie salée', 'g', 8, 600, 'paquet de 3 × 200 g', false, false, null, null, null, null),
  ('soba', 'Nouilles soba (sarrasin)', 'Épicerie salée', 'g', 10, 300, 'paquet de 300 g', false, false, null, null, null, null),
  ('gnocchi', 'Gnocchis', 'Épicerie salée', 'g', 4, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('riz', 'Riz basmati', 'Épicerie salée', 'g', 3, 1000, 'paquet de 1 kg', false, false, null, null, null, null),
  ('riz-complet', 'Riz complet', 'Épicerie salée', 'g', 3.5, 1000, 'paquet de 1 kg', false, false, null, null, null, null),
  ('riz-rond', 'Riz rond (paella)', 'Épicerie salée', 'g', 4, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('semoule', 'Semoule moyenne', 'Épicerie salée', 'g', 1.8, 1000, 'paquet de 1 kg', false, false, null, null, null, null),
  ('boulgour', 'Boulgour', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('sarrasin', 'Sarrasin décortiqué (kasha)', 'Épicerie salée', 'g', 6, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('orge', 'Orge perlé', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('epeautre', 'Petit épeautre', 'Épicerie salée', 'g', 7, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('polenta', 'Polenta précuite', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('lentilles-vertes', 'Lentilles vertes', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('lentilles-corail', 'Lentilles corail', 'Épicerie salée', 'g', 4.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('pois-casses', 'Pois cassés', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('farine-pois-chiche', 'Farine de pois chiche', 'Épicerie salée', 'g', 6, 500, 'paquet de 500 g', false, false, null, null, null, null),
  ('pois-chiches', 'Pois chiches', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null),
  ('haricots-rouges', 'Haricots rouges', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null),
  ('haricots-blancs', 'Haricots blancs', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null),
  ('haricots-noirs', 'Haricots noirs', 'Conserves et bocaux', 'piece', 1.3, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null),
  ('flageolets', 'Flageolets', 'Conserves et bocaux', 'piece', 1.2, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null),
  ('mais', 'Maïs doux', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 285 g', false, false, null, 'boîte', 'boîtes', null),
  ('tomates-concassees', 'Tomates concassées', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g', false, false, null, 'boîte', 'boîtes', null),
  ('coulis-tomate', 'Coulis de tomate (passata)', 'Conserves et bocaux', 'g', 2.6, 500, 'bocal de 500 g', false, false, null, null, null, null),
  ('concentre-tomate', 'Concentré de tomate', 'Conserves et bocaux', 'g', 7, 140, 'boîte de 140 g', false, false, null, null, null, null),
  ('tomates-sechees', 'Tomates séchées à l’huile', 'Conserves et bocaux', 'g', 22, 180, 'bocal (180 g égouttés)', false, false, null, null, null, null),
  ('lait-coco', 'Lait de coco', 'Conserves et bocaux', 'ml', 4, 400, 'boîte de 40 cl', false, false, null, null, null, null),
  ('olives-vertes', 'Olives vertes dénoyautées', 'Conserves et bocaux', 'g', 11, 150, 'bocal de 150 g', false, false, null, null, null, null),
  ('olives-noires', 'Olives noires dénoyautées', 'Conserves et bocaux', 'g', 11, 150, 'bocal de 150 g', false, false, null, null, null, null),
  ('capres', 'Câpres', 'Conserves et bocaux', 'g', 20, 90, 'bocal de 90 g égouttés', false, false, null, null, null, 4),
  ('pesto', 'Pesto au basilic', 'Conserves et bocaux', 'g', 13, 190, 'pot de 190 g', false, false, null, null, null, null),
  ('beurre-cacahuete', 'Beurre de cacahuète', 'Épicerie salée', 'g', 9, 350, 'pot de 350 g', false, false, null, null, null, null),
  ('tahini', 'Tahini (purée de sésame)', 'Épicerie salée', 'g', 16, 250, 'pot de 250 g', false, false, null, null, null, 5),
  ('cacahuetes', 'Cacahuètes grillées non salées', 'Épicerie salée', 'g', 8, 200, 'sachet de 200 g', false, false, null, null, null, null),
  ('noix-cajou', 'Noix de cajou', 'Épicerie salée', 'g', 20, 200, 'sachet de 200 g', false, false, null, null, null, null),
  ('amandes', 'Amandes effilées', 'Épicerie salée', 'g', 20, 100, 'sachet de 100 g', false, false, null, null, null, null),
  ('noix', 'Cerneaux de noix', 'Épicerie salée', 'g', 22, 150, 'sachet de 150 g', false, false, null, null, null, null),
  ('graines-sesame', 'Graines de sésame', 'Épicerie salée', 'g', 12, 100, 'sachet de 100 g', false, false, null, null, null, 3),
  ('graines-courge', 'Graines de courge', 'Épicerie salée', 'g', 15, 200, 'sachet de 200 g', false, false, null, null, null, 3),
  ('abricots-secs', 'Abricots secs', 'Épicerie salée', 'g', 11, 250, 'sachet de 250 g', false, false, null, null, null, null),
  ('raisins-secs', 'Raisins secs', 'Épicerie salée', 'g', 8, 250, 'sachet de 250 g', false, false, null, null, null, null),
  ('pruneaux', 'Pruneaux dénoyautés', 'Épicerie salée', 'g', 10, 250, 'sachet de 250 g', false, false, null, null, null, null),
  ('vin-blanc', 'Vin blanc sec (cuisine)', 'Boissons', 'ml', 5, 750, 'bouteille de 75 cl', false, false, null, null, null, null),
  ('vin-rouge', 'Vin rouge (cuisine)', 'Boissons', 'ml', 5, 750, 'bouteille de 75 cl', false, false, null, null, null, null),
  ('biere', 'Bière brune', 'Boissons', 'ml', 4, 330, 'bouteille de 33 cl', false, false, null, null, null, null),
  ('cidre', 'Cidre brut', 'Boissons', 'ml', 3, 750, 'bouteille de 75 cl', false, false, null, null, null, null),
  ('huile-olive', 'Huile d’olive', 'Épices et condiments', 'ml', 9.5, 1000, 'bouteille de 1 L', true, false, null, null, null, null),
  ('huile-neutre', 'Huile de tournesol', 'Épices et condiments', 'ml', 2.5, 1000, 'bouteille de 1 L', true, false, null, null, null, null),
  ('huile-sesame', 'Huile de sésame', 'Épices et condiments', 'ml', 16, 250, 'bouteille de 25 cl', true, false, null, null, null, null),
  ('sel', 'Sel', 'Épices et condiments', 'g', 0.6, 1000, 'paquet de 1 kg', true, true, null, null, null, null),
  ('poivre', 'Poivre noir moulu', 'Épices et condiments', 'g', 30, 50, 'pot de 50 g', true, true, null, null, null, 2.5),
  ('cumin', 'Cumin moulu', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('curry', 'Curry en poudre', 'Épices et condiments', 'g', 25, 50, 'pot de 50 g', true, true, null, null, null, 2),
  ('curcuma', 'Curcuma', 'Épices et condiments', 'g', 28, 40, 'pot de 40 g', true, true, null, null, null, 2.5),
  ('garam-masala', 'Garam masala', 'Épices et condiments', 'g', 35, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('ras-el-hanout', 'Ras el hanout', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('colombo', 'Poudre de colombo', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('paprika', 'Paprika', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2.5),
  ('paprika-fume', 'Paprika fumé', 'Épices et condiments', 'g', 40, 40, 'pot de 40 g', true, true, null, null, null, 2.5),
  ('piment-espelette', 'Piment d’Espelette', 'Épices et condiments', 'g', 120, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('coriandre-moulue', 'Coriandre moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('cardamome', 'Cardamome moulue', 'Épices et condiments', 'g', 70, 30, 'pot de 30 g', true, true, null, null, null, 2),
  ('zaatar', 'Za’atar', 'Épices et condiments', 'g', 40, 50, 'pot de 50 g', true, true, null, null, null, 1.5),
  ('sumac', 'Sumac', 'Épices et condiments', 'g', 40, 50, 'pot de 50 g', true, true, null, null, null, 2),
  ('cannelle', 'Cannelle moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('muscade', 'Noix de muscade moulue', 'Épices et condiments', 'g', 50, 30, 'pot de 30 g', true, true, null, null, null, 2),
  ('cinq-epices', 'Cinq-épices', 'Épices et condiments', 'g', 35, 40, 'pot de 40 g', true, true, null, null, null, 2),
  ('piment', 'Piment en flocons', 'Épices et condiments', 'g', 35, 30, 'pot de 30 g', true, true, null, null, null, 2),
  ('gingembre-moulu', 'Gingembre moulu', 'Épices et condiments', 'g', 35, 30, 'pot de 30 g', true, true, null, null, null, 2),
  ('herbes-provence', 'Herbes de Provence', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 1),
  ('thym', 'Thym séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1),
  ('origan', 'Origan séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1),
  ('romarin', 'Romarin séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1),
  ('badiane', 'Badiane (anis étoilé)', 'Épices et condiments', 'piece', 0.15, 20, 'sachet', true, true, null, 'étoile', 'étoiles', null),
  ('laurier', 'Laurier', 'Épices et condiments', 'piece', 0.08, 20, 'sachet de feuilles', true, true, null, 'feuille', 'feuilles', null),
  ('bouillon', 'Bouillon cube (sans lactose)', 'Épices et condiments', 'piece', 0.18, 12, 'boîte de 12', true, false, null, 'cube', 'cubes', null),
  ('sauce-soja', 'Sauce soja', 'Épices et condiments', 'ml', 7, 500, 'bouteille de 50 cl', true, true, null, null, null, null),
  ('sauce-poisson', 'Sauce poisson (nuoc-mâm)', 'Épices et condiments', 'ml', 8, 200, 'bouteille de 20 cl', true, true, null, null, null, null),
  ('sauce-hoisin', 'Sauce hoisin', 'Épices et condiments', 'g', 14, 250, 'bouteille de 250 g', true, false, null, null, null, 6),
  ('miso', 'Miso blanc', 'Épices et condiments', 'g', 22, 200, 'pot de 200 g', true, false, null, null, null, 6),
  ('harissa', 'Harissa', 'Épices et condiments', 'g', 18, 135, 'tube de 135 g', true, true, null, null, null, 5),
  ('pate-curry-rouge', 'Pâte de curry rouge', 'Épices et condiments', 'g', 25, 114, 'pot de 114 g', true, false, null, null, null, 5),
  ('pate-curry-vert', 'Pâte de curry vert', 'Épices et condiments', 'g', 25, 114, 'pot de 114 g', true, false, null, null, null, 5),
  ('vinaigre', 'Vinaigre de vin', 'Épices et condiments', 'ml', 3, 500, 'bouteille de 50 cl', true, false, null, null, null, null),
  ('vinaigre-riz', 'Vinaigre de riz', 'Épices et condiments', 'ml', 8, 250, 'bouteille de 25 cl', true, false, null, null, null, null),
  ('vinaigre-balsamique', 'Vinaigre balsamique', 'Épices et condiments', 'ml', 8, 250, 'bouteille de 25 cl', true, false, null, null, null, null),
  ('moutarde', 'Moutarde de Dijon', 'Épices et condiments', 'g', 5, 370, 'pot de 370 g', true, false, null, null, null, 5),
  ('moutarde-ancienne', 'Moutarde à l’ancienne', 'Épices et condiments', 'g', 7, 210, 'pot de 210 g', true, false, null, null, null, 5),
  ('miel', 'Miel', 'Épices et condiments', 'g', 12, 500, 'pot de 500 g', true, false, null, null, null, 7),
  ('sirop-erable', 'Sirop d’érable', 'Épices et condiments', 'g', 25, 250, 'bouteille de 250 g', true, false, null, null, null, 6),
  ('sucre', 'Sucre en poudre', 'Épices et condiments', 'g', 1.3, 1000, 'paquet de 1 kg', true, false, null, null, null, 4),
  ('cassonade', 'Sucre roux', 'Épices et condiments', 'g', 2.5, 750, 'paquet de 750 g', true, false, null, null, null, 4),
  ('farine', 'Farine de blé', 'Épices et condiments', 'g', 1, 1000, 'paquet de 1 kg', true, false, null, null, null, 3),
  ('maizena', 'Fécule de maïs (Maïzena)', 'Épices et condiments', 'g', 6, 400, 'boîte de 400 g', true, false, null, null, null, 3),
  ('chapelure', 'Chapelure', 'Épices et condiments', 'g', 4, 250, 'paquet de 250 g', true, false, null, null, null, 2.5),
  ('beurre-sans-lactose', 'Beurre doux sans lactose', 'Crèmerie et fromages', 'g', 14, 250, 'plaquette de 250 g', false, false, null, null, null, null),
  ('chocolat-noir', 'Chocolat noir pâtissier', 'Épicerie salée', 'g', 14, 200, 'tablette de 200 g', false, false, null, null, null, null),
  ('cacao', 'Cacao en poudre non sucré', 'Épicerie salée', 'g', 16, 250, 'boîte de 250 g', false, false, null, null, null, 2.5),
  ('poudre-amande', 'Poudre d’amande', 'Épicerie salée', 'g', 18, 125, 'sachet de 125 g', false, false, null, null, null, 3),
  ('noisettes', 'Noisettes en poudre', 'Épicerie salée', 'g', 20, 125, 'sachet de 125 g', false, false, null, null, null, 3),
  ('sucre-glace', 'Sucre glace', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, 3),
  ('sucre-vanille', 'Sucre vanillé', 'Épicerie salée', 'piece', 0.15, 10, 'paquet de 10 sachets', false, false, null, 'sachet', 'sachets', null),
  ('vanille-extrait', 'Extrait de vanille', 'Épicerie salée', 'ml', 60, 50, 'flacon de 5 cl', false, true, null, null, null, null),
  ('banane', 'Banane', 'Fruits et légumes', 'piece', 0.3, 1, 'pièce', false, false, 'Bananes', null, null, null),
  ('poire', 'Poire', 'Fruits et légumes', 'piece', 0.5, 1, 'pièce', false, false, 'Poires', null, null, null),
  ('orange', 'Orange', 'Fruits et légumes', 'piece', 0.45, 1, 'pièce', false, false, 'Oranges', null, null, null),
  ('fruits-rouges', 'Fruits rouges (surgelés)', 'Surgelés', 'g', 8, 500, 'sachet de 500 g', false, false, null, null, null, null),
  ('levure', 'Levure chimique', 'Épices et condiments', 'g', 12, 66, 'paquet de 6 sachets', true, false, null, null, null, 4)
on conflict (id) do nothing;

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-au-curry-et-lait-de-coco', 'recette', 'Poulet au curry et lait de coco', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Couper le poulet en cubes. Émincer l’oignon, hacher l’ail et râper le gingembre.","Faire revenir l’oignon 5 min dans l’huile, ajouter l’ail, le gingembre, le curry et le curcuma, remuer 1 min.","Ajouter le poulet et le faire dorer 5 min.","Verser les tomates et le lait de coco, saler, puis laisser mijoter 20 min à feu doux.","Pendant ce temps, cuire le riz. Servir parsemé de coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'oignon', 1::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'gingembre', 15::numeric, null, null),
  (4, 'curry', 2::numeric, 'cc', null),
  (5, 'curcuma', 1::numeric, 'cc', null),
  (6, 'tomates-concassees', 1::numeric, null, null),
  (7, 'lait-coco', 400::numeric, null, null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'huile-neutre', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-curry-et-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cuisses-de-poulet-roties-pommes-de-terre-et-carottes', 'recette', 'Cuisses de poulet rôties, pommes de terre et carottes', 'viande', 'roti-four', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 50, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C.","Couper les pommes de terre et les carottes en morceaux, les oignons en quartiers.","Tout mettre dans un grand plat avec l’ail en chemise, l’huile, le thym, la moitié du paprika, le sel et le poivre. Mélanger.","Poser les cuisses de poulet par-dessus, peau vers le haut, les frotter avec le reste du paprika et saler.","Enfourner 50 min, en arrosant les légumes à mi-cuisson."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-cuisse', 1200::numeric, null, '4 cuisses'),
  (1, 'pomme-de-terre', 800::numeric, null, null),
  (2, 'carotte', 500::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 4::numeric, null, null),
  (5, 'paprika', 2::numeric, 'cc', null),
  (6, 'thym', 1::numeric, 'cc', null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cuisses-de-poulet-roties-pommes-de-terre-et-carottes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('blanquette-de-veau-a-la-creme-de-riz', 'recette', 'Blanquette de veau à la crème de riz', 'viande', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 20, 90, true, true, null, array[]::text[], '["Mettre la viande dans une cocotte, couvrir d’eau froide avec le bouillon, l’oignon coupé, le laurier et le thym. Porter à frémissement et écumer.","Ajouter les carottes en rondelles et cuire 1 h 15 à couvert, à feu doux.","Ajouter les champignons émincés et cuire encore 15 min.","Prélever 40 cl de bouillon. Délayer la Maïzena dans la crème de riz, verser dans le bouillon et épaissir 3 min.","Égoutter la viande et les légumes, napper de sauce, ajouter le jus de citron. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'veau-blanquette', 800::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'champignon', 250::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'bouillon', 1::numeric, null, null),
  (5, 'laurier', 1::numeric, null, null),
  (6, 'thym', 0.5::numeric, 'cc', null),
  (7, 'creme-riz', 200::numeric, null, null),
  (8, 'maizena', 1::numeric, 'cs', null),
  (9, 'citron', 0.5::numeric, null, null),
  (10, 'riz', 300::numeric, null, null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'blanquette-de-veau-a-la-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boeuf-bourguignon', 'recette', 'Bœuf bourguignon', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 150, true, true, null, array[]::text[], '["Couper la viande en gros cubes. Faire dorer les lardons dans une cocotte, les retirer.","Saisir la viande en plusieurs fois dans l’huile, puis remettre les lardons. Saupoudrer de farine et remuer 2 min.","Ajouter les oignons émincés, l’ail, les carottes en rondelles, le vin, 30 cl d’eau, le bouillon, le thym et le laurier.","Couvrir et laisser mijoter 2 h 15 à feu très doux. Ajouter les champignons pour les 20 dernières minutes.","Cuire les pommes de terre à la vapeur ou à l’eau et servir avec le bourguignon (encore meilleur réchauffé)."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 900::numeric, null, null),
  (1, 'lardons', 100::numeric, null, null),
  (2, 'carotte', 400::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'champignon', 250::numeric, null, null),
  (6, 'vin-rouge', 500::numeric, null, null),
  (7, 'farine', 1::numeric, 'cs', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'laurier', 2::numeric, null, null),
  (10, 'thym', 1::numeric, 'cc', null),
  (11, 'pomme-de-terre', 800::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-bourguignon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('chili-con-carne', 'recette', 'Chili con carne', 'viande', 'chili', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, null, array[]::text[], '["Faire revenir les oignons émincés 5 min dans l’huile, puis l’ail.","Ajouter le bœuf et le faire dorer en l’émiettant.","Ajouter le cumin, le piment, l’origan, le concentré et les tomates. Saler et mijoter 20 min.","Ajouter les haricots rouges et le maïs égouttés, cuire encore 10 min.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache', 500::numeric, null, null),
  (1, 'oignon', 2::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'haricots-rouges', 2::numeric, null, null),
  (4, 'tomates-concassees', 2::numeric, null, null),
  (5, 'concentre-tomate', 30::numeric, null, null),
  (6, 'mais', 1::numeric, null, null),
  (7, 'cumin', 2::numeric, 'cc', null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'piment', 0.5::numeric, 'cc', null),
  (10, 'origan', 1::numeric, 'cc', null),
  (11, 'riz', 300::numeric, null, null),
  (12, 'huile-neutre', 1::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chili-con-carne' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('hachis-parmentier', 'recette', 'Hachis parmentier', 'viande', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre épluchées 20 min à l’eau salée. Préchauffer le four à 200 °C.","Faire revenir les oignons, l’ail et la carotte râpée dans 1 cs d’huile, ajouter le bœuf et le concentré, cuire 10 min.","Écraser les pommes de terre avec le lait chaud, le reste d’huile, la muscade, le sel et le poivre.","Étaler la viande dans le plat, couvrir de purée et parsemer d’emmental.","Gratiner 25 min au four."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1200::numeric, null, null),
  (1, 'boeuf-hache', 500::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 1::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'concentre-tomate', 30::numeric, null, null),
  (6, 'lait-sans-lactose', 200::numeric, null, null),
  (7, 'huile-olive', 2::numeric, 'cs', null),
  (8, 'emmental', 80::numeric, null, null),
  (9, 'muscade', 1::numeric, 'pincee', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'hachis-parmentier' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lasagnes-a-la-bolognaise', 'recette', 'Lasagnes à la bolognaise', 'viande', 'lasagnes', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 30, 45, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Bolognaise : faire revenir oignon, ail et carotte hachés dans 1 cs d’huile, ajouter le bœuf, puis le coulis et l’origan. Mijoter 20 min.","Béchamel sans lactose : chauffer 4 cs d’huile, ajouter la farine, puis le lait petit à petit en fouettant jusqu’à épaississement. Saler, poivrer, muscader.","Préchauffer le four à 180 °C. Alterner dans le plat : bolognaise, feuilles de lasagnes, béchamel, sur 3 couches.","Finir par la béchamel, l’emmental et le parmesan.","Cuire 40 à 45 min. Laisser reposer 10 min avant de couper."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'boeuf-hache', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'carotte', 150::numeric, null, null),
  (5, 'coulis-tomate', 700::numeric, null, null),
  (6, 'lait-sans-lactose', 600::numeric, null, null),
  (7, 'farine', 50::numeric, null, null),
  (8, 'huile-olive', 5::numeric, 'cs', null),
  (9, 'emmental', 100::numeric, null, null),
  (10, 'parmesan', 30::numeric, null, null),
  (11, 'origan', 1::numeric, 'cc', null),
  (12, 'muscade', 1::numeric, 'pincee', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lasagnes-a-la-bolognaise' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('spaghetti-bolognaise', 'recette', 'Spaghetti bolognaise', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Hacher finement l’oignon, l’ail, la carotte et le céleri. Les faire revenir 8 min dans l’huile.","Ajouter le bœuf et le faire dorer.","Ajouter le coulis, le concentré, l’origan, saler et poivrer. Mijoter 25 min à couvert.","Cuire les spaghetti al dente, les mélanger à la sauce et servir avec le parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'spaghetti', 400::numeric, null, null),
  (1, 'boeuf-hache', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'carotte', 150::numeric, null, null),
  (5, 'celeri', 1::numeric, null, null),
  (6, 'coulis-tomate', 500::numeric, null, null),
  (7, 'concentre-tomate', 30::numeric, null, null),
  (8, 'origan', 1::numeric, 'cc', null),
  (9, 'parmesan', 40::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'spaghetti-bolognaise' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tajine-de-poulet-aux-citrons-et-olives', 'recette', 'Tajine de poulet aux citrons et olives', 'viande', 'tajine', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 50, true, true, null, array[]::text[], '["Faire dorer les hauts de cuisse dans 2 cs d’huile, puis les réserver.","Faire fondre les oignons émincés et l’ail, ajouter les épices.","Remettre le poulet, ajouter 30 cl d’eau, le citron en quartiers, saler. Couvrir et mijoter 40 min.","Ajouter les olives et cuire 10 min de plus à découvert.","Préparer la semoule avec le reste d’huile et servir avec la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'oignon', 2::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'olives-vertes', 120::numeric, null, null),
  (5, 'ras-el-hanout', 2::numeric, 'cc', null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'curcuma', 1::numeric, 'cc', null),
  (8, 'gingembre-moulu', 0.5::numeric, 'cc', null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'semoule', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tajine-de-poulet-aux-citrons-et-olives' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('couscous-au-poulet-et-aux-legumes', 'recette', 'Couscous au poulet et aux légumes', 'viande', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 50, true, true, null, array[]::text[], '["Faire dorer le poulet dans 2 cs d’huile dans une grande cocotte, ajouter l’oignon émincé.","Ajouter les épices, le concentré et 1,2 L d’eau. Saler et cuire 15 min.","Ajouter les carottes et les navets en tronçons, cuire 20 min.","Ajouter les courgettes et les pois chiches égouttés, cuire 15 min.","Préparer la semoule avec le reste d’huile et un peu de bouillon. Servir avec le bouillon à part."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-cuisse', 1000::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'courgette', 400::numeric, null, null),
  (3, 'navet', 300::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'pois-chiches', 1::numeric, null, null),
  (6, 'concentre-tomate', 30::numeric, null, null),
  (7, 'ras-el-hanout', 2::numeric, 'cc', null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'cumin', 1::numeric, 'cc', null),
  (10, 'semoule', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'couscous-au-poulet-et-aux-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('porc-au-caramel-et-riz', 'recette', 'Porc au caramel et riz', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Couper le porc en cubes. Faire un caramel brun avec le sucre et 2 cs d’eau dans une cocotte.","Hors du feu, ajouter 10 cl d’eau chaude (attention aux projections), puis la sauce soja et la sauce poisson.","Ajouter le porc, les oignons émincés, l’ail et le gingembre. Cuire 30 min à couvert, puis réduire à découvert.","Cuire le riz et les haricots verts. Poivrer généreusement le porc et servir."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-echine', 600::numeric, null, null),
  (1, 'oignon', 2::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'gingembre', 15::numeric, null, null),
  (4, 'cassonade', 60::numeric, null, null),
  (5, 'sauce-soja', 3::numeric, 'cs', null),
  (6, 'sauce-poisson', 2::numeric, 'cs', null),
  (7, 'riz', 300::numeric, null, null),
  (8, 'haricots-verts', 300::numeric, null, null),
  (9, 'huile-neutre', 1::numeric, 'cs', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'porc-au-caramel-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('porc-aux-pommes-et-a-la-moutarde-puree', 'recette', 'Porc aux pommes et à la moutarde, purée', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 40, true, true, null, array[]::text[], '["Couper le filet mignon en médaillons, les dorer dans 1 cs d’huile et réserver.","Faire revenir l’oignon et les pommes en quartiers 5 min, déglacer au vin blanc.","Ajouter la crème de riz, la moutarde et le thym, remettre la viande et mijoter 15 min.","Cuire les pommes de terre et les écraser en purée avec le lait chaud et le reste d’huile. Saler et poivrer."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-filet-mignon', 600::numeric, null, null),
  (1, 'pomme', 3::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'moutarde', 2::numeric, 'cs', null),
  (4, 'creme-riz', 200::numeric, null, null),
  (5, 'vin-blanc', 100::numeric, null, null),
  (6, 'pomme-de-terre', 1000::numeric, null, null),
  (7, 'lait-sans-lactose', 200::numeric, null, null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'thym', 0.5::numeric, 'cc', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'porc-aux-pommes-et-a-la-moutarde-puree' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saucisses-aux-lentilles', 'recette', 'Saucisses aux lentilles', 'viande', 'mijote', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 40, true, true, null, array[]::text[], '["Faire dorer les saucisses et les lardons dans une cocotte. Réserver les saucisses.","Ajouter l’oignon émincé, l’ail et les carottes en rondelles, faire revenir 5 min.","Ajouter les lentilles rincées, le bouillon, le laurier, le thym et 3 fois leur volume d’eau.","Remettre les saucisses et cuire 35 min à couvert. Ajouter la moutarde en fin de cuisson."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-toulouse', 600::numeric, null, null),
  (1, 'lentilles-vertes', 300::numeric, null, null),
  (2, 'carotte', 250::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'lardons', 100::numeric, null, null),
  (6, 'laurier', 1::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'moutarde', 1::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saucisses-aux-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tartiflette', 'recette', 'Tartiflette', 'viande', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre à l’eau 20 min, les éplucher et les couper en rondelles. Préchauffer le four à 200 °C.","Faire revenir les lardons et les oignons émincés, déglacer au vin blanc.","Dans le plat, alterner pommes de terre et lardons, verser la crème de riz et poivrer.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut.","Enfourner 25 min jusqu’à ce que ce soit bien gratiné."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1200::numeric, null, null),
  (1, 'reblochon', 450::numeric, null, null),
  (2, 'lardons', 200::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'vin-blanc', 100::numeric, null, null),
  (5, 'creme-riz', 100::numeric, null, null),
  (6, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tartiflette' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-pates-au-jambon', 'recette', 'Gratin de pâtes au jambon', 'viande', 'gratin', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pâtes 2 min de moins que le temps indiqué. Préchauffer le four à 200 °C.","Faire revenir les champignons émincés dans 1 cs d’huile.","Béchamel : chauffer le reste d’huile, ajouter la farine, puis le lait en fouettant jusqu’à épaississement. Assaisonner.","Mélanger pâtes, jambon en lanières, champignons et béchamel. Verser dans le plat et couvrir d’emmental.","Gratiner 20 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'coquillettes', 400::numeric, null, null),
  (1, 'jambon-blanc', 240::numeric, null, null),
  (2, 'champignon', 250::numeric, null, null),
  (3, 'lait-sans-lactose', 500::numeric, null, null),
  (4, 'farine', 40::numeric, null, null),
  (5, 'huile-olive', 3::numeric, 'cs', null),
  (6, 'emmental', 120::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-pates-au-jambon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('quiche-lorraine-sans-creme', 'recette', 'Quiche lorraine sans crème', 'viande', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer un moule avec la pâte et la piquer.","Faire dorer les lardons à sec et les répartir sur la pâte.","Battre les œufs avec le lait, la crème de riz, la muscade et le poivre (pas de sel, les lardons le sont).","Verser sur les lardons, parsemer d’emmental.","Cuire 40 min. Se mange chaud ou froid, avec une salade."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-brisee', 1::numeric, null, null),
  (1, 'lardons', 200::numeric, null, null),
  (2, 'oeuf', 4::numeric, null, null),
  (3, 'lait-sans-lactose', 250::numeric, null, null),
  (4, 'creme-riz', 200::numeric, null, null),
  (5, 'emmental', 80::numeric, null, null),
  (6, 'muscade', 1::numeric, 'pincee', null),
  (7, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quiche-lorraine-sans-creme' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boulettes-de-boeuf-a-la-tomate-et-semoule', 'recette', 'Boulettes de bœuf à la tomate et semoule', 'viande', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, true, true, null, array[]::text[], '["Mélanger le bœuf, l’œuf, la chapelure, la moitié du persil haché, le cumin, le paprika, le sel et le poivre. Former une vingtaine de boulettes.","Les faire dorer dans 1 cs d’huile, puis réserver.","Faire revenir l’oignon et l’ail, ajouter les courgettes en dés et les tomates. Cuire 10 min.","Remettre les boulettes dans la sauce et mijoter 15 min.","Servir avec la semoule et le reste de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache', 500::numeric, null, null),
  (1, 'oeuf', 1::numeric, null, null),
  (2, 'chapelure', 40::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'persil', 0.5::numeric, null, null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'tomates-concassees', 2::numeric, null, null),
  (9, 'courgette', 300::numeric, null, null),
  (10, 'semoule', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boulettes-de-boeuf-a-la-tomate-et-semoule' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-teriyaki-brocoli-et-riz', 'recette', 'Poulet teriyaki, brocoli et riz', 'viande', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Préparer la sauce : sauce soja, miel, ail et gingembre râpés, Maïzena et 5 cl d’eau.","Cuire le riz. Détailler le brocoli en fleurettes et le cuire 4 min à la vapeur.","Saisir le poulet en lanières dans l’huile 6 min.","Verser la sauce et laisser napper 2 min. Ajouter le brocoli et l’huile de sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'brocoli', 500::numeric, null, null),
  (2, 'sauce-soja', 5::numeric, 'cs', null),
  (3, 'miel', 2::numeric, 'cs', null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'maizena', 1::numeric, 'cc', null),
  (7, 'riz', 300::numeric, null, null),
  (8, 'huile-neutre', 2::numeric, 'cs', null),
  (9, 'huile-sesame', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-teriyaki-brocoli-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('riz-cantonais-au-jambon-et-petits-pois', 'recette', 'Riz cantonais au jambon et petits pois', 'viande', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire le riz la veille ou 2 h avant et le laisser refroidir (il saute mieux).","Faire une omelette fine avec les œufs battus dans 1 cs d’huile, la couper en lanières.","Faire revenir l’oignon émincé, ajouter les petits pois et cuire 5 min.","Ajouter le riz et le reste d’huile, faire sauter 5 min à feu vif.","Ajouter le jambon en dés, l’omelette et la sauce soja. Poivrer."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 300::numeric, null, null),
  (1, 'jambon-blanc', 240::numeric, null, null),
  (2, 'oeuf', 3::numeric, null, null),
  (3, 'petits-pois', 250::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'sauce-soja', 3::numeric, 'cs', null),
  (6, 'huile-neutre', 3::numeric, 'cs', null),
  (7, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'riz-cantonais-au-jambon-et-petits-pois' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('emince-de-dinde-aux-champignons-et-tagliatelles', 'recette', 'Émincé de dinde aux champignons et tagliatelles', 'viande', 'poelee', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Couper la dinde en lanières et la faire dorer dans l’huile. Réserver.","Faire revenir les échalotes et les champignons émincés 8 min.","Ajouter la crème de riz et la moutarde, remettre la dinde, assaisonner et mijoter 5 min.","Cuire les tagliatelles, mélanger à la sauce et parsemer de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 600::numeric, null, null),
  (1, 'champignon', 400::numeric, null, null),
  (2, 'echalote', 2::numeric, null, null),
  (3, 'creme-riz', 200::numeric, null, null),
  (4, 'moutarde', 1::numeric, 'cs', null),
  (5, 'tagliatelles', 350::numeric, null, null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'huile-olive', 2::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'emince-de-dinde-aux-champignons-et-tagliatelles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('navarin-d-agneau-printanier', 'recette', 'Navarin d’agneau printanier', 'viande', 'mijote', 'pommes de terre', array['printemps']::text[], 4, 25, 90, true, true, null, array[]::text[], '["Faire dorer l’agneau dans l’huile, ajouter l’oignon et l’ail, saupoudrer de farine.","Ajouter le concentré, 60 cl d’eau, le thym et le laurier. Couvrir et cuire 45 min.","Ajouter les carottes, les navets et les pommes de terre en morceaux, cuire 35 min.","Ajouter les petits pois 10 min avant la fin. Rectifier l’assaisonnement."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-epaule', 900::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'navet', 300::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'pomme-de-terre', 600::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'concentre-tomate', 30::numeric, null, null),
  (8, 'farine', 1::numeric, 'cs', null),
  (9, 'thym', 1::numeric, 'cc', null),
  (10, 'laurier', 1::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'navarin-d-agneau-printanier' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-aux-champignons-et-creme-de-riz', 'recette', 'Poulet aux champignons et crème de riz', 'viande', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Dorer le poulet en morceaux dans l’huile, réserver.","Faire revenir l’oignon, l’ail et les champignons 8 min.","Déglacer au vin blanc, ajouter la crème de riz et le poulet. Mijoter 15 min.","Cuire le riz et servir parsemé de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'champignon', 400::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 1::numeric, null, null),
  (4, 'creme-riz', 200::numeric, null, null),
  (5, 'vin-blanc', 100::numeric, null, null),
  (6, 'riz', 300::numeric, null, null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-aux-champignons-et-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('colombo-de-porc', 'recette', 'Colombo de porc', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 60, true, true, null, array[]::text[], '["Mélanger le porc en cubes avec la moitié de la poudre de colombo, l’ail et le jus de citron vert (30 min si possible).","Faire revenir les oignons dans l’huile, ajouter la viande et la dorer.","Ajouter le reste de colombo, le thym et 50 cl d’eau. Cuire 30 min à couvert.","Ajouter les pommes de terre et les courgettes en morceaux, cuire 25 min. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-echine', 700::numeric, null, null),
  (1, 'pomme-de-terre', 400::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'colombo', 3::numeric, 'cc', null),
  (6, 'citron-vert', 1::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'huile-neutre', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'colombo-de-porc' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('potee-au-chou-et-saucisse-de-morteau', 'recette', 'Potée au chou et saucisse de Morteau', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 20, 75, true, true, null, array[]::text[], '["Blanchir le chou coupé en quartiers 5 min à l’eau bouillante, égoutter.","Faire revenir les lardons et l’oignon dans une grande cocotte.","Ajouter le chou, les carottes, la saucisse piquée, le bouillon, le laurier, le thym et 1 L d’eau. Cuire 45 min à couvert.","Ajouter les pommes de terre et cuire 25 min. Couper la saucisse en rondelles pour servir."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-morteau', 350::numeric, null, null),
  (1, 'lardons', 200::numeric, null, null),
  (2, 'chou-vert', 1::numeric, null, null),
  (3, 'carotte', 400::numeric, null, null),
  (4, 'pomme-de-terre', 800::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'laurier', 2::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'potee-au-chou-et-saucisse-de-morteau' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pot-au-feu', 'recette', 'Pot-au-feu', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 25, 180, true, true, null, array[]::text[], '["Mettre la viande dans une grande marmite, couvrir d’eau froide, porter à ébullition et écumer.","Ajouter l’oignon, le bouillon, le laurier, le thym, le sel et le poivre. Cuire 2 h à petits frémissements.","Ajouter les carottes, les poireaux, les navets et le céleri en tronçons, cuire 40 min.","Ajouter les pommes de terre et cuire 25 min. Servir avec de la moutarde ; garder le bouillon pour une soupe."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 1000::numeric, null, null),
  (1, 'carotte', 500::numeric, null, null),
  (2, 'poireau', 2::numeric, null, null),
  (3, 'navet', 300::numeric, null, null),
  (4, 'celeri', 2::numeric, null, null),
  (5, 'pomme-de-terre', 600::numeric, null, null),
  (6, 'oignon', 1::numeric, null, null),
  (7, 'laurier', 2::numeric, null, null),
  (8, 'thym', 1::numeric, 'cc', null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null),
  (12, 'moutarde', null::numeric, 'qs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pot-au-feu' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('mafe-de-poulet', 'recette', 'Mafé de poulet', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 50, true, true, null, array[]::text[], '["Faire dorer le poulet dans l’huile, ajouter les oignons et l’ail.","Ajouter les tomates, le concentré, le bouillon et 50 cl d’eau. Cuire 15 min.","Délayer le beurre de cacahuète dans un peu de sauce et l’incorporer.","Ajouter la patate douce et les carottes en morceaux, le paprika et le piment. Cuire 35 min à feu doux en remuant.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'beurre-cacahuete', 120::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'concentre-tomate', 30::numeric, null, null),
  (4, 'patate-douce', 400::numeric, null, null),
  (5, 'carotte', 200::numeric, null, null),
  (6, 'oignon', 2::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'piment', 1::numeric, 'pincee', null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'riz', 300::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'mafe-de-poulet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-a-la-provencale', 'recette', 'Poulet à la provençale', 'viande', 'mijote', 'riz', array['ete']::text[], 4, 20, 40, true, true, null, array[]::text[], '["Dorer le poulet dans 2 cs d’huile, réserver.","Faire revenir l’oignon et l’ail, ajouter les tomates en dés et les courgettes en demi-rondelles.","Déglacer au vin blanc, remettre le poulet, ajouter les herbes. Couvrir et cuire 30 min.","Ajouter les olives 5 min avant la fin. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'tomate', 600::numeric, null, null),
  (2, 'courgette', 400::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'olives-noires', 80::numeric, null, null),
  (6, 'herbes-provence', 2::numeric, 'cc', null),
  (7, 'vin-blanc', 100::numeric, null, null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-a-la-provencale' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('carbonade-flamande', 'recette', 'Carbonade flamande', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 20, 150, true, true, null, array[]::text[], '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, saupoudrer de farine et de cassonade.","Remettre la viande, verser la bière, le vinaigre, ajouter thym et laurier.","Tartiner la moutarde à la surface, couvrir et mijoter 2 h 30 à feu très doux.","Servir avec des pommes de terre vapeur."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 900::numeric, null, null),
  (1, 'oignon', 3::numeric, null, null),
  (2, 'biere', 660::numeric, null, null),
  (3, 'cassonade', 1::numeric, 'cs', null),
  (4, 'moutarde', 2::numeric, 'cs', null),
  (5, 'vinaigre', 1::numeric, 'cs', null),
  (6, 'farine', 1::numeric, 'cs', null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'laurier', 2::numeric, null, null),
  (9, 'pomme-de-terre', 800::numeric, null, null),
  (10, 'huile-neutre', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'carbonade-flamande' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-au-poulet-pesto-et-tomates-cerises', 'recette', 'Pâtes au poulet, pesto et tomates cerises', 'viande', 'pates', 'pâtes', array['ete']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Cuire les pâtes al dente.","Faire dorer le poulet en dés et les courgettes en petits dés dans l’huile 8 min.","Ajouter les tomates cerises coupées en deux, cuire 2 min.","Mélanger avec les pâtes et le pesto, parsemer de parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 400::numeric, null, null),
  (1, 'poulet-filet', 500::numeric, null, null),
  (2, 'pesto', 150::numeric, null, null),
  (3, 'tomate-cerise', 250::numeric, null, null),
  (4, 'courgette', 300::numeric, null, null),
  (5, 'parmesan', 30::numeric, null, null),
  (6, 'huile-olive', 1::numeric, 'cs', null),
  (7, 'sel', 0.5::numeric, 'cc', null),
  (8, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-poulet-pesto-et-tomates-cerises' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-courgettes-au-boeuf-hache', 'recette', 'Gratin de courgettes au bœuf haché', 'viande', 'gratin', 'riz', array['ete']::text[], 4, 20, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Couper les courgettes en rondelles et les faire revenir 10 min dans 1 cs d’huile. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates et les herbes, cuire 10 min.","Alterner courgettes et viande dans le plat, couvrir d’emmental.","Gratiner 25 min. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'courgette', 1000::numeric, null, null),
  (1, 'boeuf-hache', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'emmental', 100::numeric, null, null),
  (6, 'herbes-provence', 1::numeric, 'cc', null),
  (7, 'riz', 250::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-courgettes-au-boeuf-hache' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('moussaka-sans-lactose', 'recette', 'Moussaka sans lactose', 'viande', 'gratin', 'pommes de terre', array['ete']::text[], 4, 30, 50, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Couper les aubergines et les pommes de terre en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates, le paprika et la cannelle, cuire 15 min.","Béchamel : 3 cs d’huile, la farine puis le lait. Hors du feu, ajouter l’œuf battu.","Monter : pommes de terre, aubergines, viande, aubergines, béchamel, parmesan.","Cuire 30 min à 180 °C. Laisser reposer 10 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'aubergine', 800::numeric, null, null),
  (1, 'pomme-de-terre', 400::numeric, null, null),
  (2, 'boeuf-hache', 500::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'cannelle', 0.5::numeric, 'cc', null),
  (8, 'lait-sans-lactose', 400::numeric, null, null),
  (9, 'farine', 35::numeric, null, null),
  (10, 'oeuf', 1::numeric, null, null),
  (11, 'parmesan', 30::numeric, null, null),
  (12, 'huile-olive', 6::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'moussaka-sans-lactose' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-au-citron-et-au-thym-boulgour', 'recette', 'Poulet au citron et au thym, boulgour', 'viande', 'roti-four', 'boulgour', array['printemps', 'ete']::text[], 4, 15, 40, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Mélanger le poulet avec le jus d’un citron, l’ail écrasé, le thym, 2 cs d’huile, sel et poivre.","Disposer dans un plat avec les courgettes en morceaux, les oignons en quartiers et le second citron en rondelles.","Rôtir 40 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon, 12 min. Servir avec le jus de cuisson."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'citron', 2::numeric, null, null),
  (2, 'ail', 4::numeric, null, null),
  (3, 'thym', 1::numeric, 'cc', null),
  (4, 'courgette', 400::numeric, null, null),
  (5, 'oignon-rouge', 2::numeric, null, null),
  (6, 'boulgour', 280::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-citron-et-au-thym-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saucisses-a-la-tomate-et-polenta', 'recette', 'Saucisses à la tomate et polenta', 'viande', 'mijote', 'polenta', array['automne', 'hiver']::text[], 4, 10, 30, true, true, null, array[]::text[], '["Dorer les saucisses coupées en tronçons dans 1 cs d’huile.","Ajouter l’oignon et l’ail, puis les tomates et les herbes. Mijoter 20 min.","Cuire les haricots verts à la vapeur.","Cuire la polenta dans 1 L d’eau salée en remuant 5 min, ajouter le reste d’huile et le parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-toulouse', 600::numeric, null, null),
  (1, 'oignon', 1::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'tomates-concassees', 2::numeric, null, null),
  (4, 'herbes-provence', 1::numeric, 'cc', null),
  (5, 'haricots-verts', 300::numeric, null, null),
  (6, 'polenta', 250::numeric, null, null),
  (7, 'parmesan', 30::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saucisses-a-la-tomate-et-polenta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('dinde-au-curry-et-patate-douce', 'recette', 'Dinde au curry et patate douce', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les épices.","Ajouter la dinde en cubes et la dorer 5 min.","Ajouter la patate douce en dés, le lait de coco et 10 cl d’eau. Saler et cuire 20 min.","Ajouter les épinards 2 min avant la fin. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 600::numeric, null, null),
  (1, 'patate-douce', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'curry', 2::numeric, 'cc', null),
  (5, 'garam-masala', 1::numeric, 'cc', null),
  (6, 'lait-coco', 400::numeric, null, null),
  (7, 'epinards-frais', 100::numeric, null, null),
  (8, 'riz', 250::numeric, null, null),
  (9, 'huile-neutre', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dinde-au-curry-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('wok-de-boeuf-aux-legumes-et-nouilles', 'recette', 'Wok de bœuf aux légumes et nouilles', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Cuire les nouilles selon le paquet, les égoutter et les huiler légèrement.","Saisir le bœuf 2 min à feu très vif dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, le gingembre et les légumes 6 min.","Ajouter les nouilles, le bœuf, la sauce soja et le miel. Sauter 2 min et finir avec l’huile de sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-emince', 400::numeric, null, null),
  (1, 'nouilles', 250::numeric, null, null),
  (2, 'poelee-asiatique', 600::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'sauce-soja', 4::numeric, 'cs', null),
  (7, 'miel', 1::numeric, 'cs', null),
  (8, 'huile-neutre', 2::numeric, 'cs', null),
  (9, 'huile-sesame', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'wok-de-boeuf-aux-legumes-et-nouilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cassoulet-express', 'recette', 'Cassoulet express', 'viande', 'mijote', 'haricots', array['automne', 'hiver']::text[], 4, 15, 45, true, true, 'cocotte allant au four', array['four']::text[], '["Préchauffer le four à 180 °C. Dorer les saucisses en tronçons et les cuisses de canard dans leur graisse.","Faire revenir l’oignon, l’ail et les carottes en dés dans la même cocotte.","Ajouter les haricots égouttés, les tomates, le paprika, le thym, le laurier et 20 cl d’eau. Remettre les viandes (canard effiloché).","Saupoudrer de chapelure et enfourner 35 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-toulouse', 600::numeric, null, null),
  (1, 'canard-confit', 2::numeric, null, null),
  (2, 'haricots-blancs', 3::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 3::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'thym', 1::numeric, 'cc', null),
  (9, 'laurier', 1::numeric, null, null),
  (10, 'chapelure', 30::numeric, null, null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cassoulet-express' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('parmentier-de-patate-douce-au-poulet', 'recette', 'Parmentier de patate douce au poulet', 'viande', 'gratin', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les patates douces et les pommes de terre en morceaux 20 min à l’eau. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le poulet en petits dés, ajouter les épinards et cuire 5 min.","Écraser les légumes avec le lait, l’huile, la muscade, le sel et le poivre.","Mettre le poulet dans le plat, couvrir de purée et d’emmental. Gratiner 20 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'patate-douce', 800::numeric, null, null),
  (1, 'pomme-de-terre', 400::numeric, null, null),
  (2, 'poulet-filet', 500::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'epinards-surgeles', 300::numeric, null, null),
  (6, 'lait-sans-lactose', 150::numeric, null, null),
  (7, 'emmental', 80::numeric, null, null),
  (8, 'muscade', 1::numeric, 'pincee', null),
  (9, 'huile-olive', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'parmentier-de-patate-douce-au-poulet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gnocchis-poeles-saucisse-et-epinards', 'recette', 'Gnocchis poêlés, saucisse et épinards', 'viande', 'poelee', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Retirer la peau des saucisses et faire dorer la chair émiettée dans une grande poêle.","Ajouter l’huile et les gnocchis, les faire dorer 8 min en remuant.","Ajouter l’ail, les tomates cerises et les épinards, cuire 3 min jusqu’à ce que les épinards tombent.","Poivrer et parsemer de parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'gnocchi', 800::numeric, null, null),
  (1, 'saucisse-toulouse', 400::numeric, null, null),
  (2, 'epinards-frais', 200::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'parmesan', 30::numeric, null, null),
  (6, 'huile-olive', 2::numeric, 'cs', null),
  (7, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gnocchis-poeles-saucisse-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-au-chorizo-et-a-la-tomate', 'recette', 'Pâtes au chorizo et à la tomate', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Faire revenir le chorizo en rondelles à sec 3 min, puis l’oignon et l’ail dans l’huile.","Ajouter les tomates et mijoter 12 min.","Ajouter les épinards et les laisser tomber 2 min.","Mélanger avec les pâtes cuites al dente et parsemer de parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 400::numeric, null, null),
  (1, 'chorizo', 150::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'epinards-frais', 100::numeric, null, null),
  (6, 'parmesan', 30::numeric, null, null),
  (7, 'huile-olive', 1::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-chorizo-et-a-la-tomate' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('riz-au-poulet-et-chorizo', 'recette', 'Riz au poulet et chorizo', 'viande', 'riz-plat', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Dorer le poulet en morceaux dans l’huile, puis le chorizo en rondelles. Réserver.","Faire revenir l’oignon et l’ail, ajouter le paprika, le riz et les tomates.","Verser 70 cl de bouillon chaud, remettre le poulet et le chorizo, cuire 18 min à couvert.","Ajouter les petits pois, cuire 5 min et servir avec le citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 300::numeric, null, null),
  (1, 'poulet-haut-cuisse', 800::numeric, null, null),
  (2, 'chorizo', 120::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'petits-pois', 200::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'citron', 1::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'riz-au-poulet-et-chorizo' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('goulash-de-boeuf', 'recette', 'Goulash de bœuf', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 120, true, true, null, array[]::text[], '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, ajouter l’ail, le paprika et le cumin, remuer 1 min sans laisser brûler.","Remettre la viande, ajouter le concentré, les tomates, le bouillon, le laurier et 60 cl d’eau. Couvrir et mijoter 1 h 15.","Ajouter les carottes et les pommes de terre en morceaux, cuire 40 min. Encore meilleur réchauffé."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 800::numeric, null, null),
  (1, 'oignon', 3::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'paprika', 3::numeric, 'cs', null),
  (4, 'cumin', 1::numeric, 'cc', null),
  (5, 'concentre-tomate', 40::numeric, null, null),
  (6, 'tomates-concassees', 1::numeric, null, null),
  (7, 'carotte', 300::numeric, null, null),
  (8, 'pomme-de-terre', 700::numeric, null, null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'laurier', 1::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'goulash-de-boeuf' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-au-paprika-et-creme-de-riz', 'recette', 'Poulet au paprika et crème de riz', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Dorer le poulet dans l’huile, réserver.","Faire revenir les oignons 8 min, ajouter l’ail et le paprika.","Ajouter les tomates, le bouillon et 20 cl d’eau, remettre le poulet. Couvrir et cuire 25 min.","Ajouter la crème de riz, réduire 5 min. Servir avec le riz et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'oignon', 2::numeric, null, null),
  (2, 'ail', 1::numeric, null, null),
  (3, 'paprika', 2::numeric, 'cs', null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'creme-riz', 200::numeric, null, null),
  (6, 'bouillon', 1::numeric, null, null),
  (7, 'riz', 300::numeric, null, null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'huile-neutre', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-paprika-et-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-de-crevettes-au-lait-de-coco', 'recette', 'Curry de crevettes au lait de coco', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter le curry.","Ajouter les tomates et le lait de coco, saler et mijoter 10 min.","Ajouter les crevettes décongelées et les épinards, chauffer 4 min (pas plus, elles durciraient).","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes', 400::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'curry', 2::numeric, 'cc', null),
  (7, 'epinards-frais', 100::numeric, null, null),
  (8, 'citron-vert', 1::numeric, null, null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-de-crevettes-au-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('parmentier-de-colin', 'recette', 'Parmentier de colin', 'poisson', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre 20 min à l’eau salée. Pocher le colin 8 min dans le lait frémissant, l’égoutter en gardant le lait.","Faire fondre les poireaux émincés dans 1 cs d’huile 10 min.","Écraser les pommes de terre avec le lait de cuisson, le reste d’huile, la muscade, le sel et le poivre.","Émietter le poisson avec le jus de citron, le mélanger aux poireaux et étaler dans le plat. Couvrir de purée et d’emmental.","Gratiner 20 min à 200 °C."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 600::numeric, null, null),
  (1, 'pomme-de-terre', 1200::numeric, null, null),
  (2, 'poireau', 2::numeric, null, null),
  (3, 'lait-sans-lactose', 300::numeric, null, null),
  (4, 'huile-olive', 3::numeric, 'cs', null),
  (5, 'emmental', 80::numeric, null, null),
  (6, 'citron', 0.5::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'parmentier-de-colin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saumon-au-four-pommes-de-terre-et-haricots-verts', 'recette', 'Saumon au four, pommes de terre et haricots verts', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, 'grande plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C. Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile, le paprika, les herbes et le sel.","Rôtir 20 min.","Ajouter les haricots verts, les pavés de saumon, l’ail et les rondelles de citron, arroser du reste d’huile.","Cuire encore 15 min. Poivrer au moment de servir."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'pomme-de-terre', 900::numeric, null, null),
  (2, 'haricots-verts', 400::numeric, null, null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'paprika', 1::numeric, 'cc', null),
  (6, 'herbes-provence', 1::numeric, 'cc', null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-au-four-pommes-de-terre-et-haricots-verts' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-au-thon-et-a-la-tomate', 'recette', 'Pâtes au thon et à la tomate', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile.","Ajouter les tomates et l’origan, mijoter 15 min.","Ajouter le thon émietté et les olives, chauffer 2 min.","Mélanger avec les pâtes cuites al dente et servir avec le parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 400::numeric, null, null),
  (1, 'thon-boite', 2::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'olives-noires', 60::numeric, null, null),
  (6, 'origan', 1::numeric, 'cc', null),
  (7, 'parmesan', 30::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-thon-et-a-la-tomate' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('quiche-thon-tomate-et-moutarde', 'recette', 'Quiche thon, tomate et moutarde', 'poisson', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule, piquer la pâte et la badigeonner de moutarde.","Répartir le thon émietté.","Battre les œufs avec le lait, la crème de riz, le sel et le poivre, verser sur le thon.","Disposer les rondelles de tomate et l’emmental. Cuire 40 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-brisee', 1::numeric, null, null),
  (1, 'thon-boite', 2::numeric, null, null),
  (2, 'tomate', 300::numeric, null, null),
  (3, 'oeuf', 3::numeric, null, null),
  (4, 'lait-sans-lactose', 200::numeric, null, null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cs', null),
  (7, 'emmental', 60::numeric, null, null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quiche-thon-tomate-et-moutarde' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('colin-a-la-provencale-et-riz', 'recette', 'Colin à la provençale et riz', 'poisson', 'mijote', 'riz', array['ete']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates et les courgettes en dés et les herbes. Cuire 15 min.","Poser les filets de colin sur la sauce, saler, couvrir et cuire 8 min.","Ajouter les olives et le basilic.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 600::numeric, null, null),
  (1, 'tomate', 600::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'olives-noires', 60::numeric, null, null),
  (6, 'herbes-provence', 1::numeric, 'cc', null),
  (7, 'basilic', 0.5::numeric, null, null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'colin-a-la-provencale-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cabillaud-au-lait-de-coco-et-gingembre', 'recette', 'Cabillaud au lait de coco et gingembre', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail, le gingembre râpé et les carottes en fins bâtonnets 5 min.","Ajouter le curcuma et le lait de coco, saler et porter à frémissement.","Déposer le cabillaud en gros morceaux, couvrir et cuire 8 min.","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 600::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'gingembre', 20::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'carotte', 200::numeric, null, null),
  (6, 'curcuma', 1::numeric, 'cc', null),
  (7, 'citron-vert', 1::numeric, null, null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'huile-neutre', 1::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-au-lait-de-coco-et-gingembre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('paella-express-aux-crevettes-et-colin', 'recette', 'Paella express aux crevettes et colin', 'poisson', 'riz-plat', 'riz', array['ete']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates en dés et cuire 5 min.","Ajouter le riz, le paprika et le curcuma, remuer 2 min, puis verser 80 cl de bouillon chaud.","Cuire 15 min sans remuer. Ajouter le colin en morceaux et les petits pois, cuire 8 min.","Ajouter les crevettes, couvrir et laisser reposer 5 min. Servir avec des quartiers de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz-rond', 300::numeric, null, null),
  (1, 'crevettes', 250::numeric, null, null),
  (2, 'colin', 400::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'tomate', 300::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'paprika', 2::numeric, 'cc', null),
  (8, 'curcuma', 1::numeric, 'cc', null),
  (9, 'bouillon', 2::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'paella-express-aux-crevettes-et-colin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tajine-de-poisson-aux-pommes-de-terre', 'recette', 'Tajine de poisson aux pommes de terre', 'poisson', 'tajine', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Préparer la marinade : coriandre hachée, ail, cumin, paprika, curcuma, jus de citron, huile et sel. Y enrober le poisson.","Disposer dans une cocotte les pommes de terre en rondelles, les carottes, puis les tomates.","Ajouter 15 cl d’eau, couvrir et cuire 20 min.","Poser le poisson et les olives dessus, napper du reste de marinade, cuire 12 min à couvert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 600::numeric, null, null),
  (1, 'pomme-de-terre', 600::numeric, null, null),
  (2, 'tomate', 400::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'ail', 3::numeric, null, null),
  (6, 'cumin', 1::numeric, 'cc', null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'curcuma', 1::numeric, 'cc', null),
  (9, 'coriandre', 1::numeric, null, null),
  (10, 'olives-vertes', 80::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tajine-de-poisson-aux-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saumon-teriyaki-et-nouilles-sautees', 'recette', 'Saumon teriyaki et nouilles sautées', 'poisson', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Mélanger sauce soja, miel, gingembre et ail râpés.","Cuire le saumon en cubes 4 min dans 1 cs d’huile, ajouter la moitié de la sauce et laquer 1 min. Réserver.","Cuire les nouilles. Faire sauter les légumes 6 min dans le reste d’huile.","Ajouter les nouilles et le reste de sauce, puis le saumon et l’huile de sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'nouilles', 250::numeric, null, null),
  (2, 'poelee-asiatique', 500::numeric, null, null),
  (3, 'sauce-soja', 4::numeric, 'cs', null),
  (4, 'miel', 2::numeric, 'cs', null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'ail', 1::numeric, null, null),
  (7, 'huile-neutre', 2::numeric, 'cs', null),
  (8, 'huile-sesame', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-teriyaki-et-nouilles-sautees' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lasagnes-saumon-et-epinards', 'recette', 'Lasagnes saumon et épinards', 'poisson', 'lasagnes', 'pâtes', array['automne', 'hiver']::text[], 4, 25, 40, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire dégeler et égoutter les épinards, les faire revenir avec l’ail. Couper le saumon en dés.","Béchamel : chauffer l’huile, ajouter la farine, puis le lait en fouettant. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, saumon et béchamel sur 3 couches.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'saumon', 500::numeric, null, null),
  (2, 'epinards-surgeles', 600::numeric, null, null),
  (3, 'lait-sans-lactose', 600::numeric, null, null),
  (4, 'farine', 50::numeric, null, null),
  (5, 'huile-olive', 4::numeric, 'cs', null),
  (6, 'ail', 1::numeric, null, null),
  (7, 'emmental', 100::numeric, null, null),
  (8, 'muscade', 1::numeric, 'pincee', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lasagnes-saumon-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-poisson-aux-poireaux', 'recette', 'Gratin de poisson aux poireaux', 'poisson', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre en rondelles 10 min à l’eau. Préchauffer le four à 200 °C.","Faire fondre les poireaux émincés dans l’huile 10 min.","Délayer la Maïzena dans le lait, ajouter la crème de riz et faire épaissir 2 min. Assaisonner.","Dans le plat : pommes de terre, poireaux, poisson en morceaux, puis la sauce et le comté.","Cuire 25 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 500::numeric, null, null),
  (1, 'poireau', 3::numeric, null, null),
  (2, 'pomme-de-terre', 700::numeric, null, null),
  (3, 'creme-riz', 200::numeric, null, null),
  (4, 'lait-sans-lactose', 200::numeric, null, null),
  (5, 'maizena', 1::numeric, 'cs', null),
  (6, 'comte', 80::numeric, null, null),
  (7, 'huile-olive', 1::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-poisson-aux-poireaux' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('galettes-de-thon-et-pommes-de-terre', 'recette', 'Galettes de thon et pommes de terre', 'poisson', 'galettes', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, true, true, null, array['four']::text[], '["Cuire les pommes de terre 20 min à l’eau et les écraser.","Mélanger avec le thon, les œufs, l’oignon et le persil hachés, le zeste du citron, le paprika, le sel et le poivre.","Former 12 galettes et les passer dans la chapelure.","Les dorer 3 min par face dans l’huile. Servir avec les haricots verts et le citron. Se réchauffent au four ou à la poêle."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 800::numeric, null, null),
  (1, 'thon-boite', 3::numeric, null, null),
  (2, 'oeuf', 2::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'persil', 0.5::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'chapelure', 60::numeric, null, null),
  (7, 'haricots-verts', 400::numeric, null, null),
  (8, 'huile-neutre', 4::numeric, 'cs', null),
  (9, 'paprika', 1::numeric, 'cc', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'galettes-de-thon-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('spaghetti-aux-sardines-et-citron', 'recette', 'Spaghetti aux sardines et citron', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, true, true, null, array[]::text[], '["Dorer la chapelure à sec dans une poêle, réserver.","Cuire les spaghetti.","Faire revenir l’ail et le piment dans l’huile, ajouter les tomates cerises puis les sardines émiettées.","Mélanger avec les pâtes, le zeste et le jus du citron et le persil. Parsemer de chapelure dorée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'spaghetti', 400::numeric, null, null),
  (1, 'sardines-boite', 3::numeric, null, null),
  (2, 'ail', 3::numeric, null, null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'persil', 1::numeric, null, null),
  (6, 'chapelure', 40::numeric, null, null),
  (7, 'piment', 1::numeric, 'pincee', null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'spaghetti-aux-sardines-et-citron' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('riz-frit-aux-crevettes', 'recette', 'Riz frit aux crevettes', 'poisson', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire le riz à l’avance et le laisser refroidir.","Brouiller les œufs dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, les carottes en petits dés et les petits pois 6 min.","Ajouter le riz et le reste d’huile, sauter 4 min, puis les crevettes, les œufs, la sauce soja et l’huile de sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 300::numeric, null, null),
  (1, 'crevettes', 300::numeric, null, null),
  (2, 'oeuf', 3::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'carotte', 150::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'sauce-soja', 3::numeric, 'cs', null),
  (8, 'huile-neutre', 3::numeric, 'cs', null),
  (9, 'huile-sesame', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'riz-frit-aux-crevettes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('chaudree-de-poisson-au-mais', 'recette', 'Chaudrée de poisson au maïs', 'poisson', 'soupe', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Faire revenir le poireau et la carotte en dés dans l’huile 5 min.","Ajouter les pommes de terre en cubes, le bouillon, le paprika, le thym et 50 cl d’eau. Cuire 15 min.","Ajouter le lait, le maïs égoutté et le colin en morceaux. Cuire 8 min à frémissement.","Écraser grossièrement quelques pommes de terre pour épaissir, ajouter la ciboulette. Se transporte bien en bocal ou en thermos."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 500::numeric, null, null),
  (1, 'pomme-de-terre', 600::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'poireau', 1::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'lait-sans-lactose', 500::numeric, null, null),
  (6, 'bouillon', 1::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'thym', 0.5::numeric, 'cc', null),
  (9, 'ciboulette', 0.5::numeric, null, null),
  (10, 'huile-olive', 1::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chaudree-de-poisson-au-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-au-saumon-et-creme-de-riz', 'recette', 'Pâtes au saumon et crème de riz', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, true, true, null, array[]::text[], '["Cuire les tagliatelles.","Faire revenir l’échalote dans l’huile, ajouter le saumon en dés et le cuire 3 min.","Ajouter la crème de riz, le zeste du citron et les épinards. Chauffer 2 min.","Mélanger avec les pâtes, ajouter un filet de jus de citron et la ciboulette."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tagliatelles', 350::numeric, null, null),
  (1, 'saumon', 400::numeric, null, null),
  (2, 'creme-riz', 200::numeric, null, null),
  (3, 'echalote', 1::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'epinards-frais', 100::numeric, null, null),
  (6, 'ciboulette', 0.5::numeric, null, null),
  (7, 'huile-olive', 1::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-saumon-et-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saumon-en-papillote-et-boulgour-aux-legumes', 'recette', 'Saumon en papillote et boulgour aux légumes', 'poisson', 'roti-four', 'boulgour', array['ete']::text[], 4, 15, 25, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C.","Répartir les courgettes en fins rubans et les tomates cerises sur 4 feuilles de papier cuisson, poser les pavés, ajouter citron, huile, sel et poivre. Fermer.","Cuire 20 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon. Servir avec le basilic."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'courgette', 400::numeric, null, null),
  (2, 'tomate-cerise', 250::numeric, null, null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'boulgour', 280::numeric, null, null),
  (5, 'basilic', 0.5::numeric, null, null),
  (6, 'bouillon', 1::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-en-papillote-et-boulgour-aux-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cabillaud-a-la-tomate-et-aux-pois-chiches', 'recette', 'Cabillaud à la tomate et aux pois chiches', 'poisson', 'mijote', 'légumineuses', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les tomates et les pois chiches égouttés, mijoter 12 min.","Ajouter les épinards, puis poser le cabillaud en morceaux. Couvrir et cuire 8 min.","Arroser de jus de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 500::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'epinards-frais', 150::numeric, null, null),
  (8, 'citron', 0.5::numeric, null, null),
  (9, 'huile-olive', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-a-la-tomate-et-aux-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-courgettes-au-thon', 'recette', 'Gratin de courgettes au thon', 'poisson', 'gratin', 'riz', array['ete']::text[], 4, 15, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Faire revenir les courgettes en rondelles avec l’ail dans l’huile 10 min. Préchauffer le four à 180 °C.","Battre les œufs avec la crème de riz, la moitié de l’emmental, les herbes, le sel et le poivre.","Mélanger courgettes et thon émietté dans le plat, verser l’appareil et le reste d’emmental.","Cuire 30 min. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'courgette', 1000::numeric, null, null),
  (1, 'thon-boite', 2::numeric, null, null),
  (2, 'oeuf', 3::numeric, null, null),
  (3, 'creme-riz', 200::numeric, null, null),
  (4, 'emmental', 100::numeric, null, null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'herbes-provence', 1::numeric, 'cc', null),
  (7, 'riz', 250::numeric, null, null),
  (8, 'huile-olive', 1::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-courgettes-au-thon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boulettes-de-poisson-sauce-tomate-et-semoule', 'recette', 'Boulettes de poisson sauce tomate et semoule', 'poisson', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, true, true, null, array['mixeur']::text[], '["Mixer le colin décongelé et bien égoutté avec l’œuf, la chapelure, la moitié du persil, l’ail, le zeste du citron, le sel et le poivre.","Former des boulettes et les dorer dans 2 cs d’huile.","Ajouter le coulis et le cumin, mijoter 15 min.","Préparer la semoule avec le reste d’huile, servir avec le persil et un trait de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 600::numeric, null, null),
  (1, 'oeuf', 1::numeric, null, null),
  (2, 'chapelure', 50::numeric, null, null),
  (3, 'persil', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'coulis-tomate', 500::numeric, null, null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'semoule', 300::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boulettes-de-poisson-sauce-tomate-et-semoule' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('couscous-de-poisson', 'recette', 'Couscous de poisson', 'poisson', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1 L d’eau. Saler.","Ajouter les carottes et les navets, cuire 15 min, puis les courgettes et les pois chiches, 10 min.","Déposer le poisson en gros morceaux dans le bouillon et cuire 8 min à frémissement.","Préparer la semoule avec le reste d’huile, servir avec la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 600::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'navet', 200::numeric, null, null),
  (4, 'pois-chiches', 1::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'concentre-tomate', 30::numeric, null, null),
  (7, 'ras-el-hanout', 2::numeric, 'cc', null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'semoule', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'couscous-de-poisson' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('wok-de-crevettes-aux-legumes-et-riz', 'recette', 'Wok de crevettes aux légumes et riz', 'poisson', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, true, true, null, array[]::text[], '["Cuire le riz.","Faire sauter l’ail, le gingembre et les légumes 6 min à feu vif.","Ajouter les crevettes, la sauce soja et le miel, sauter 2 min.","Ajouter le jus de citron vert et les cacahuètes concassées."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes', 400::numeric, null, null),
  (1, 'poelee-asiatique', 600::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'gingembre', 15::numeric, null, null),
  (4, 'sauce-soja', 3::numeric, 'cs', null),
  (5, 'miel', 1::numeric, 'cs', null),
  (6, 'citron-vert', 1::numeric, null, null),
  (7, 'riz', 300::numeric, null, null),
  (8, 'cacahuetes', 40::numeric, null, null),
  (9, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'wok-de-crevettes-aux-legumes-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('bol-de-boulgour-au-saumon-epinards-et-citron', 'recette', 'Bol de boulgour au saumon, épinards et citron', 'poisson', 'bol', 'boulgour', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire le boulgour 12 min dans 2 fois son volume d’eau salée.","Cuire le saumon 4 min par face dans 1 cs d’huile, l’effeuiller.","Faire tomber les épinards avec l’ail 2 min, ajouter les pois chiches.","Mélanger le tout avec le jus du citron, la sauce soja et le reste d’huile. Se mange chaud ou froid."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boulgour', 250::numeric, null, null),
  (1, 'saumon', 400::numeric, null, null),
  (2, 'epinards-frais', 150::numeric, null, null),
  (3, 'pois-chiches', 1::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'sauce-soja', 2::numeric, 'cs', null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-boulgour-au-saumon-epinards-et-citron' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cabillaud-au-paprika-fume-et-pommes-de-terre-roties', 'recette', 'Cabillaud au paprika fumé et pommes de terre rôties', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, 'grande plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C. Mélanger les pommes de terre en quartiers et l’oignon avec 3 cs d’huile, la moitié du paprika et le sel.","Rôtir 25 min.","Ajouter les tomates cerises et le cabillaud, badigeonné du reste d’huile, de l’ail écrasé et du reste de paprika.","Cuire 12 à 15 min. Servir avec le citron et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 600::numeric, null, null),
  (1, 'pomme-de-terre', 900::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'paprika', 2::numeric, 'cc', null),
  (5, 'tomate-cerise', 250::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'huile-olive', 4::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-au-paprika-fume-et-pommes-de-terre-roties' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-de-pois-chiches-et-epinards', 'recette', 'Curry de pois chiches et épinards', 'vegetarien', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter les tomates, le lait de coco et les épinards. Saler et cuire 10 min.","Ajouter les pois chiches égouttés et mijoter 10 min.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-chiches', 2::numeric, null, null),
  (1, 'epinards-surgeles', 400::numeric, null, null),
  (2, 'lait-coco', 400::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'curry', 2::numeric, 'cc', null),
  (8, 'garam-masala', 1::numeric, 'cc', null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'huile-neutre', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-de-pois-chiches-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('dahl-de-lentilles-corail', 'recette', 'Dahl de lentilles corail', 'vegetarien', 'dahl', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile avec les épices.","Ajouter les lentilles rincées, les tomates, le lait de coco et 50 cl d’eau. Saler.","Cuire 20 min en remuant, jusqu’à ce que les lentilles soient fondantes.","Ajouter les épinards et le jus de citron. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-corail', 300::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'curcuma', 1::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'garam-masala', 1::numeric, 'cc', null),
  (9, 'epinards-frais', 100::numeric, null, null),
  (10, 'citron', 0.5::numeric, null, null),
  (11, 'riz', 250::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dahl-de-lentilles-corail' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('chili-sin-carne', 'recette', 'Chili sin carne', 'vegetarien', 'chili', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Faire revenir les oignons, l’ail et la carotte râpée dans l’huile.","Ajouter les épices, les lentilles rincées, les tomates et 50 cl d’eau. Cuire 25 min.","Ajouter les haricots rouges et le maïs égouttés, cuire 10 min.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-rouges', 2::numeric, null, null),
  (1, 'lentilles-vertes', 150::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'mais', 1::numeric, null, null),
  (4, 'oignon', 2::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'carotte', 200::numeric, null, null),
  (7, 'cumin', 2::numeric, 'cc', null),
  (8, 'paprika', 2::numeric, 'cc', null),
  (9, 'piment', 0.5::numeric, 'cc', null),
  (10, 'origan', 1::numeric, 'cc', null),
  (11, 'riz', 250::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chili-sin-carne' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lasagnes-aux-legumes-du-soleil', 'recette', 'Lasagnes aux légumes du soleil', 'vegetarien', 'lasagnes', 'pâtes', array['ete']::text[], 4, 30, 45, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire revenir l’oignon, l’ail, les courgettes et les aubergines en dés dans 2 cs d’huile 15 min. Ajouter le coulis.","Béchamel : 4 cs d’huile, la farine, puis le lait en fouettant. Assaisonner.","Préchauffer le four à 180 °C. Alterner lasagnes, légumes et béchamel sur 3 couches.","Finir par la béchamel, la mozzarella et le parmesan. Cuire 40 min. Ajouter le basilic."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'courgette', 500::numeric, null, null),
  (2, 'aubergine', 400::numeric, null, null),
  (3, 'coulis-tomate', 500::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'lait-sans-lactose', 500::numeric, null, null),
  (7, 'farine', 45::numeric, null, null),
  (8, 'huile-olive', 6::numeric, 'cs', null),
  (9, 'mozzarella', 125::numeric, null, null),
  (10, 'parmesan', 30::numeric, null, null),
  (11, 'basilic', 0.5::numeric, null, null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lasagnes-aux-legumes-du-soleil' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-dauphinois-et-salade-de-lentilles', 'recette', 'Gratin dauphinois et salade de lentilles', 'vegetarien', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 60, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 160 °C. Couper les pommes de terre en fines rondelles.","Les cuire 10 min dans le lait avec l’ail, la muscade, le sel et le poivre.","Verser dans le plat frotté d’ail, ajouter la crème de riz et le comté. Cuire 50 min.","Cuire les lentilles 25 min, les assaisonner avec l’échalote, la moutarde, le vinaigre et l’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1200::numeric, null, null),
  (1, 'lait-sans-lactose', 500::numeric, null, null),
  (2, 'creme-riz', 200::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'comte', 100::numeric, null, null),
  (5, 'muscade', 1::numeric, 'pincee', null),
  (6, 'lentilles-vertes', 200::numeric, null, null),
  (7, 'echalote', 1::numeric, null, null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'vinaigre', 1::numeric, 'cs', null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-dauphinois-et-salade-de-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('quiche-aux-poireaux-et-au-chevre', 'recette', 'Quiche aux poireaux et au chèvre', 'vegetarien', 'quiche', 'pâte', array['automne', 'hiver']::text[], 4, 15, 40, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte.","Faire fondre les poireaux émincés dans l’huile 12 min.","Battre les œufs avec le lait, la crème de riz, la muscade, le sel et le poivre.","Étaler les poireaux sur la pâte, verser l’appareil et disposer les rondelles de chèvre. Cuire 40 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-brisee', 1::numeric, null, null),
  (1, 'poireau', 3::numeric, null, null),
  (2, 'chevre', 150::numeric, null, null),
  (3, 'oeuf', 3::numeric, null, null),
  (4, 'lait-sans-lactose', 200::numeric, null, null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'huile-olive', 1::numeric, 'cs', null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quiche-aux-poireaux-et-au-chevre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('minestrone', 'recette', 'Minestrone', 'vegetarien', 'soupe', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Faire revenir le poireau, le céleri, les carottes et l’ail dans l’huile 5 min.","Ajouter les tomates, le bouillon et 1,2 L d’eau. Cuire 15 min.","Ajouter les courgettes, les haricots blancs et les pâtes, cuire 12 min.","Servir avec une cuillère de pesto et du parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'carotte', 200::numeric, null, null),
  (1, 'courgette', 300::numeric, null, null),
  (2, 'poireau', 1::numeric, null, null),
  (3, 'celeri', 2::numeric, null, null),
  (4, 'haricots-blancs', 1::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'pates', 150::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'bouillon', 2::numeric, null, null),
  (9, 'pesto', 60::numeric, null, null),
  (10, 'parmesan', 40::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'minestrone' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('soupe-de-lentilles-corail-carottes-et-cumin', 'recette', 'Soupe de lentilles corail, carottes et cumin', 'vegetarien', 'soupe', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 25, true, true, null, array['mixeur']::text[], '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les carottes en rondelles, les lentilles, le bouillon et 1,2 L d’eau. Cuire 20 min.","Mixer avec le lait de coco et le jus de citron.","Servir avec la coriandre. Se transporte en thermos."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-corail', 250::numeric, null, null),
  (1, 'carotte', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 1::numeric, null, null),
  (4, 'cumin', 2::numeric, 'cc', null),
  (5, 'paprika', 1::numeric, 'cc', null),
  (6, 'lait-coco', 200::numeric, null, null),
  (7, 'bouillon', 1::numeric, null, null),
  (8, 'citron', 0.5::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'huile-olive', 1::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('ratatouille-oeufs-et-semoule', 'recette', 'Ratatouille, œufs et semoule', 'vegetarien', 'mijote', 'semoule', array['ete']::text[], 4, 25, 45, true, true, null, array[]::text[], '["Couper tous les légumes en dés.","Faire revenir les aubergines dans 3 cs d’huile 10 min, ajouter oignons, ail et courgettes, puis tomates et herbes.","Saler, couvrir et mijoter 30 min.","Creuser 4 puits, y casser les œufs, couvrir et cuire 8 min. Servir avec la semoule."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'courgette', 600::numeric, null, null),
  (1, 'aubergine', 500::numeric, null, null),
  (2, 'tomate', 700::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'herbes-provence', 2::numeric, 'cc', null),
  (6, 'oeuf', 4::numeric, null, null),
  (7, 'semoule', 300::numeric, null, null),
  (8, 'huile-olive', 5::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'ratatouille-oeufs-et-semoule' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('moussaka-vegetarienne-aux-lentilles', 'recette', 'Moussaka végétarienne aux lentilles', 'vegetarien', 'gratin', 'lentilles', array['ete']::text[], 4, 30, 50, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Couper les aubergines en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Cuire les lentilles 20 min. Faire revenir l’oignon et l’ail, ajouter tomates, lentilles et cannelle, cuire 10 min.","Béchamel : 3 cs d’huile, la farine, puis le lait. Hors du feu, ajouter l’œuf.","Monter : aubergines, lentilles, aubergines, béchamel et feta émiettée. Cuire 30 min à 180 °C."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'aubergine', 900::numeric, null, null),
  (1, 'lentilles-vertes', 200::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'cannelle', 0.5::numeric, 'cc', null),
  (6, 'lait-sans-lactose', 400::numeric, null, null),
  (7, 'farine', 35::numeric, null, null),
  (8, 'oeuf', 1::numeric, null, null),
  (9, 'feta', 100::numeric, null, null),
  (10, 'huile-olive', 6::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'moussaka-vegetarienne-aux-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-alla-norma-aubergines-tomate-mozzarella', 'recette', 'Pâtes alla Norma (aubergines, tomate, mozzarella)', 'vegetarien', 'pates', 'pâtes', array['ete']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Couper les aubergines en dés et les faire dorer 15 min dans 3 cs d’huile.","Ajouter l’ail, le piment et les tomates, saler et mijoter 15 min.","Cuire les pâtes al dente et les mélanger à la sauce.","Ajouter la mozzarella en dés, le basilic et le parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 400::numeric, null, null),
  (1, 'aubergine', 600::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'basilic', 1::numeric, null, null),
  (5, 'mozzarella', 125::numeric, null, null),
  (6, 'parmesan', 30::numeric, null, null),
  (7, 'huile-olive', 4::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-alla-norma-aubergines-tomate-mozzarella' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gnocchis-gratines-tomate-mozzarella', 'recette', 'Gnocchis gratinés tomate-mozzarella', 'vegetarien', 'gratin', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C.","Faire revenir l’ail dans l’huile, ajouter le coulis et l’origan, cuire 5 min.","Mélanger la sauce avec les gnocchis crus et les épinards dans le plat.","Couvrir de mozzarella et de parmesan, cuire 20 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'gnocchi', 1000::numeric, null, null),
  (1, 'coulis-tomate', 500::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'epinards-frais', 150::numeric, null, null),
  (4, 'mozzarella', 250::numeric, null, null),
  (5, 'parmesan', 30::numeric, null, null),
  (6, 'origan', 1::numeric, 'cc', null),
  (7, 'huile-olive', 1::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gnocchis-gratines-tomate-mozzarella' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tortilla-de-patatas', 'recette', 'Tortilla de patatas', 'vegetarien', 'omelette', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Couper les pommes de terre en fines lamelles et les oignons en fines tranches.","Les cuire 20 min à feu doux dans l’huile, sans les dorer. Égoutter.","Battre les œufs avec le paprika, saler, poivrer, ajouter les pommes de terre et laisser reposer 5 min.","Cuire dans une poêle huilée 8 min, retourner avec une assiette et cuire 4 min.","Servir avec les haricots verts. Excellente froide en boîte à lunch."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 800::numeric, null, null),
  (1, 'oeuf', 8::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'huile-olive', 6::numeric, 'cs', null),
  (4, 'paprika', 1::numeric, 'cc', null),
  (5, 'haricots-verts', 300::numeric, null, null),
  (6, 'sel', 1::numeric, 'cc', null),
  (7, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tortilla-de-patatas' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('frittata-de-courgettes-a-la-feta-et-boulgour', 'recette', 'Frittata de courgettes à la feta et boulgour', 'vegetarien', 'omelette', 'boulgour', array['ete']::text[], 4, 15, 25, true, true, 'moule à manqué (24 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Faire revenir l’oignon et les courgettes en dés dans 2 cs d’huile 10 min.","Battre les œufs avec la menthe, le sel et le poivre, ajouter les légumes et la feta émiettée.","Verser dans un moule huilé et cuire 20 min au four.","Cuire le boulgour et le mélanger avec les tomates en dés et le reste d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'courgette', 600::numeric, null, null),
  (2, 'feta', 150::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'menthe', 0.5::numeric, null, null),
  (5, 'boulgour', 200::numeric, null, null),
  (6, 'tomate', 300::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'frittata-de-courgettes-a-la-feta-et-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('couscous-aux-legumes-et-pois-chiches', 'recette', 'Couscous aux légumes et pois chiches', 'vegetarien', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 45, true, true, null, array[]::text[], '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1,2 L d’eau. Saler.","Ajouter les carottes, les navets et la courge en morceaux, cuire 25 min.","Ajouter les courgettes, les pois chiches et les raisins, cuire 15 min.","Préparer la semoule avec le reste d’huile. Servir le bouillon à part."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'carotte', 300::numeric, null, null),
  (1, 'courgette', 400::numeric, null, null),
  (2, 'navet', 300::numeric, null, null),
  (3, 'butternut', 400::numeric, null, null),
  (4, 'pois-chiches', 2::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'concentre-tomate', 30::numeric, null, null),
  (7, 'ras-el-hanout', 2::numeric, 'cc', null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'raisins-secs', 50::numeric, null, null),
  (10, 'semoule', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'couscous-aux-legumes-et-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tajine-de-legumes-aux-abricots', 'recette', 'Tajine de légumes aux abricots', 'vegetarien', 'tajine', 'semoule', array['automne', 'hiver']::text[], 4, 20, 40, true, true, null, array[]::text[], '["Faire revenir les oignons et l’ail dans 2 cs d’huile avec les épices.","Ajouter la patate douce et les carottes en morceaux, 40 cl d’eau, saler. Cuire 20 min à couvert.","Ajouter les pois chiches, les abricots coupés et le miel. Cuire 15 min.","Servir avec la semoule et la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'patate-douce', 500::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'pois-chiches', 2::numeric, null, null),
  (3, 'abricots-secs', 100::numeric, null, null),
  (4, 'oignon', 2::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'ras-el-hanout', 2::numeric, 'cc', null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'cannelle', 0.5::numeric, 'cc', null),
  (9, 'miel', 1::numeric, 'cs', null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'semoule', 300::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tajine-de-legumes-aux-abricots' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-chou-fleur-et-pommes-de-terre', 'recette', 'Gratin de chou-fleur et pommes de terre', 'vegetarien', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire le chou-fleur en fleurettes et les pommes de terre en morceaux 12 min à la vapeur. Préchauffer le four à 200 °C.","Béchamel : huile et farine, puis le lait en fouettant. Hors du feu, ajouter les œufs et la moitié du comté.","Mettre les légumes dans le plat, napper de béchamel et couvrir du reste de comté.","Gratiner 25 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'chou-fleur', 1::numeric, null, null),
  (1, 'pomme-de-terre', 600::numeric, null, null),
  (2, 'lait-sans-lactose', 600::numeric, null, null),
  (3, 'farine', 45::numeric, null, null),
  (4, 'huile-olive', 3::numeric, 'cs', null),
  (5, 'comte', 120::numeric, null, null),
  (6, 'oeuf', 2::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-chou-fleur-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-au-pesto-haricots-verts-et-pommes-de-terre', 'recette', 'Pâtes au pesto, haricots verts et pommes de terre', 'vegetarien', 'pates', 'pâtes', array['ete']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Cuire les pommes de terre en petits dés 5 min dans une grande casserole d’eau salée.","Ajouter les pâtes et les haricots verts, et cuire le temps indiqué sur le paquet.","Égoutter en gardant une louche d’eau, mélanger avec le pesto, l’huile et un peu d’eau.","Ajouter les tomates cerises et le parmesan."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 350::numeric, null, null),
  (1, 'pomme-de-terre', 300::numeric, null, null),
  (2, 'haricots-verts', 300::numeric, null, null),
  (3, 'pesto', 150::numeric, null, null),
  (4, 'parmesan', 40::numeric, null, null),
  (5, 'tomate-cerise', 250::numeric, null, null),
  (6, 'huile-olive', 1::numeric, 'cs', null),
  (7, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-pesto-haricots-verts-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('falafels-au-four-et-semoule-aux-herbes', 'recette', 'Falafels au four et semoule aux herbes', 'vegetarien', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, true, true, 'plaque de four', array['four', 'mixeur']::text[], '["Préchauffer le four à 200 °C. Mixer les pois chiches égouttés avec l’oignon, l’ail, les herbes, le cumin, le paprika, la farine et le sel.","Former des boulettes, les huiler (2 cs) et les cuire 25 min en les retournant à mi-cuisson.","Préparer la semoule, ajouter les tomates en dés, le jus du citron et le reste d’huile.","Servir les falafels sur la semoule."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-chiches', 3::numeric, null, null),
  (1, 'oignon', 1::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'persil', 1::numeric, null, null),
  (4, 'coriandre', 0.5::numeric, null, null),
  (5, 'cumin', 2::numeric, 'cc', null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'farine', 3::numeric, 'cs', null),
  (8, 'semoule', 250::numeric, null, null),
  (9, 'tomate', 300::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'huile-olive', 5::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'falafels-au-four-et-semoule-aux-herbes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('wok-de-tofu-brocoli-et-nouilles', 'recette', 'Wok de tofu, brocoli et nouilles', 'vegetarien', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Couper le tofu en cubes, l’enrober de Maïzena et le dorer dans 2 cs d’huile. Réserver.","Cuire les nouilles.","Faire sauter l’ail, le gingembre, le brocoli en fleurettes et les carottes 6 min.","Ajouter les nouilles, le tofu, la sauce soja, le miel, puis l’huile de sésame et les cacahuètes."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tofu', 400::numeric, null, null),
  (1, 'brocoli', 500::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'nouilles', 250::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'sauce-soja', 4::numeric, 'cs', null),
  (7, 'miel', 1::numeric, 'cs', null),
  (8, 'maizena', 1::numeric, 'cc', null),
  (9, 'cacahuetes', 40::numeric, null, null),
  (10, 'huile-neutre', 3::numeric, 'cs', null),
  (11, 'huile-sesame', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'wok-de-tofu-brocoli-et-nouilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('riz-saute-au-tofu-et-legumes', 'recette', 'Riz sauté au tofu et légumes', 'vegetarien', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire le riz à l’avance et le laisser refroidir.","Dorer le tofu en dés avec le cinq-épices dans 1 cs d’huile.","Faire sauter l’oignon, les carottes et les petits pois, puis le riz avec le reste d’huile.","Ajouter les œufs battus, remuer jusqu’à ce qu’ils prennent, puis le tofu et la sauce soja."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 300::numeric, null, null),
  (1, 'tofu', 400::numeric, null, null),
  (2, 'oeuf', 2::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'sauce-soja', 4::numeric, 'cs', null),
  (7, 'cinq-epices', 0.5::numeric, 'cc', null),
  (8, 'huile-neutre', 3::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'riz-saute-au-tofu-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('parmentier-vegetarien-aux-lentilles', 'recette', 'Parmentier végétarien aux lentilles', 'vegetarien', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les lentilles 25 min et les pommes de terre 20 min. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail, les carottes râpées et les champignons hachés dans 1 cs d’huile.","Ajouter les lentilles, le concentré et le thym, cuire 5 min.","Écraser les pommes de terre avec le lait et le reste d’huile. Monter le parmentier, couvrir d’emmental et gratiner 20 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1200::numeric, null, null),
  (1, 'lentilles-vertes', 250::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'champignon', 250::numeric, null, null),
  (6, 'concentre-tomate', 30::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'lait-sans-lactose', 200::numeric, null, null),
  (9, 'emmental', 80::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'parmentier-vegetarien-aux-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-aux-champignons-et-creme-de-riz', 'recette', 'Pâtes aux champignons et crème de riz', 'vegetarien', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Faire dorer les champignons émincés dans l’huile à feu vif, ajouter échalotes et ail.","Ajouter la crème de riz, saler, poivrer et réduire 3 min.","Mélanger avec les tagliatelles cuites, le parmesan et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tagliatelles', 350::numeric, null, null),
  (1, 'champignon', 500::numeric, null, null),
  (2, 'echalote', 2::numeric, null, null),
  (3, 'ail', 1::numeric, null, null),
  (4, 'creme-riz', 200::numeric, null, null),
  (5, 'parmesan', 40::numeric, null, null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'huile-olive', 2::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-aux-champignons-et-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('polenta-cremeuse-et-poelee-de-champignons', 'recette', 'Polenta crémeuse et poêlée de champignons', 'vegetarien', 'poelee', 'polenta', array['automne']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Faire dorer les champignons avec l’ail et le thym dans 2 cs d’huile.","Porter le lait et 50 cl d’eau à ébullition, verser la polenta en pluie et cuire 5 min en remuant.","Ajouter le parmesan et le reste d’huile.","Cuire les œufs 6 min (mollets). Servir polenta, champignons, œuf et persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'polenta', 250::numeric, null, null),
  (1, 'lait-sans-lactose', 500::numeric, null, null),
  (2, 'parmesan', 60::numeric, null, null),
  (3, 'champignon', 600::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'persil', 0.5::numeric, null, null),
  (6, 'oeuf', 4::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'thym', 0.5::numeric, 'cc', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'polenta-cremeuse-et-poelee-de-champignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour', 'recette', 'Chou-fleur rôti au curcuma, pois chiches et boulgour', 'vegetarien', 'roti-four', 'boulgour', array['automne', 'hiver']::text[], 4, 15, 35, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 210 °C. Mélanger le chou-fleur en fleurettes, les pois chiches, l’oignon et les épices avec 3 cs d’huile.","Rôtir 30 min sur une plaque.","Cuire le boulgour, l’assaisonner avec le jus du citron et le reste d’huile.","Servir avec le persil et la feta émiettée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'chou-fleur', 1::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'curcuma', 1::numeric, 'cc', null),
  (4, 'paprika', 1::numeric, 'cc', null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'boulgour', 250::numeric, null, null),
  (7, 'citron', 1::numeric, null, null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'feta', 100::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lentilles-mijotees-aux-carottes', 'recette', 'Lentilles mijotées aux carottes', 'vegetarien', 'mijote', 'lentilles', array['hiver']::text[], 4, 15, 35, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail, le céleri et les carottes dans l’huile.","Ajouter les lentilles, les tomates, le bouillon, le laurier, le thym et 80 cl d’eau. Cuire 30 min.","Cuire les œufs durs 10 min.","Ajouter la moutarde aux lentilles et servir avec les œufs coupés en deux."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-vertes', 350::numeric, null, null),
  (1, 'carotte', 400::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'celeri', 2::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'laurier', 1::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'oeuf', 4::numeric, null, null),
  (10, 'moutarde', 1::numeric, 'cs', null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lentilles-mijotees-aux-carottes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lasagnes-epinards-et-chevre', 'recette', 'Lasagnes épinards et chèvre', 'vegetarien', 'lasagnes', 'pâtes', array['hiver']::text[], 4, 25, 40, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire revenir les épinards dégelés et égouttés avec l’ail dans 1 cs d’huile.","Béchamel : 4 cs d’huile, la farine, puis le lait. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, chèvre émietté et béchamel.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'epinards-surgeles', 750::numeric, null, null),
  (2, 'chevre', 180::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'lait-sans-lactose', 600::numeric, null, null),
  (5, 'farine', 50::numeric, null, null),
  (6, 'huile-olive', 5::numeric, 'cs', null),
  (7, 'emmental', 80::numeric, null, null),
  (8, 'muscade', 1::numeric, 'pincee', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lasagnes-epinards-et-chevre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tarte-a-la-tomate-moutarde-et-lentilles', 'recette', 'Tarte à la tomate, moutarde et lentilles', 'vegetarien', 'quiche', 'pâte', array['ete']::text[], 4, 15, 35, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Foncer le moule et tartiner la pâte de moutarde.","Parsemer de comté, puis disposer les tomates en rondelles. Ajouter les herbes, 1 cs d’huile, sel et poivre.","Cuire 35 min.","Cuire les lentilles 25 min et les assaisonner avec l’échalote, le vinaigre et le reste d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-brisee', 1::numeric, null, null),
  (1, 'tomate', 800::numeric, null, null),
  (2, 'moutarde', 3::numeric, 'cs', null),
  (3, 'comte', 80::numeric, null, null),
  (4, 'herbes-provence', 1::numeric, 'cc', null),
  (5, 'lentilles-vertes', 200::numeric, null, null),
  (6, 'echalote', 1::numeric, null, null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tarte-a-la-tomate-moutarde-et-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('butternut-rotie-boulgour-et-feta', 'recette', 'Butternut rôtie, boulgour et feta', 'vegetarien', 'roti-four', 'boulgour', array['automne', 'hiver']::text[], 4, 15, 35, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C. Couper la butternut en cubes et l’oignon en quartiers.","Mélanger avec 3 cs d’huile, le cumin, le paprika, le miel, le sel et le poivre. Rôtir 35 min.","Cuire le boulgour 12 min.","Mélanger boulgour, légumes rôtis et épinards, ajouter la feta et le reste d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'butternut', 1000::numeric, null, null),
  (1, 'boulgour', 250::numeric, null, null),
  (2, 'feta', 150::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'epinards-frais', 100::numeric, null, null),
  (5, 'miel', 1::numeric, 'cs', null),
  (6, 'paprika', 1::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'huile-olive', 4::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'butternut-rotie-boulgour-et-feta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cassoulet-vegetarien', 'recette', 'Cassoulet végétarien', 'vegetarien', 'mijote', 'haricots', array['hiver']::text[], 4, 15, 40, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Faire revenir l’oignon, le poireau, l’ail, les carottes et les champignons dans 2 cs d’huile.","Ajouter les haricots égouttés, les tomates, le bouillon, le thym, le laurier et 20 cl d’eau.","Verser dans un plat, couvrir de chapelure mélangée au reste d’huile.","Cuire 35 min jusqu’à ce que le dessus soit doré."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-blancs', 3::numeric, null, null),
  (1, 'carotte', 300::numeric, null, null),
  (2, 'poireau', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'champignon', 250::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'laurier', 1::numeric, null, null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'chapelure', 40::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cassoulet-vegetarien' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('bol-de-boulgour-pois-chiches-rotis-et-legumes', 'recette', 'Bol de boulgour, pois chiches rôtis et légumes', 'vegetarien', 'bol', 'boulgour', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C. Rôtir les pois chiches et la patate douce en dés avec 2 cs d’huile, le cumin et le paprika 30 min.","Cuire le boulgour 12 min.","Préparer la sauce : jus de citron, sauce soja et reste d’huile.","Assembler boulgour, légumes rôtis, carottes râpées et épinards. Napper de sauce. Se mange chaud ou froid."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boulgour', 250::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'patate-douce', 500::numeric, null, null),
  (3, 'epinards-frais', 100::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'paprika', 2::numeric, 'cc', null),
  (6, 'cumin', 1::numeric, 'cc', null),
  (7, 'citron', 1::numeric, null, null),
  (8, 'sauce-soja', 2::numeric, 'cs', null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-boulgour-pois-chiches-rotis-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-patates-douces-et-epinards', 'recette', 'Gratin de patates douces et épinards', 'vegetarien', 'gratin', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 45, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Couper les patates douces en fines rondelles.","Faire revenir les épinards dégelés avec l’ail dans l’huile.","Battre les œufs avec la crème de riz, la muscade, le sel et le poivre.","Alterner patates douces et épinards dans le plat, verser la crème, ajouter le chèvre. Cuire 45 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'patate-douce', 1000::numeric, null, null),
  (1, 'epinards-surgeles', 500::numeric, null, null),
  (2, 'creme-riz', 400::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'chevre', 150::numeric, null, null),
  (5, 'oeuf', 2::numeric, null, null),
  (6, 'muscade', 1::numeric, 'pincee', null),
  (7, 'huile-olive', 1::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-patates-douces-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('quiche-sans-pate-au-brocoli', 'recette', 'Quiche sans pâte au brocoli', 'vegetarien', 'quiche', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, 'moule à manqué (26 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Cuire le brocoli en fleurettes 5 min à la vapeur.","Battre les œufs avec la farine, puis le lait, la muscade, le sel, le poivre et l’emmental.","Ajouter le brocoli et l’oignon émincé revenu dans l’huile, verser dans un moule.","Cuire 35 min. Servir avec les pommes de terre cuites à la vapeur."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'brocoli', 500::numeric, null, null),
  (1, 'oeuf', 6::numeric, null, null),
  (2, 'lait-sans-lactose', 300::numeric, null, null),
  (3, 'farine', 60::numeric, null, null),
  (4, 'emmental', 120::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'pomme-de-terre', 500::numeric, null, null),
  (7, 'huile-olive', 2::numeric, 'cs', null),
  (8, 'muscade', 1::numeric, 'pincee', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quiche-sans-pate-au-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-de-legumes-d-hiver-au-lait-de-coco', 'recette', 'Curry de légumes d’hiver au lait de coco', 'vegetarien', 'curry', 'riz', array['hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter la patate douce en dés, les lentilles, le lait de coco et 40 cl d’eau. Saler et cuire 10 min.","Ajouter le chou-fleur en petites fleurettes et cuire 15 min.","Servir avec le riz et la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'chou-fleur', 1::numeric, null, null),
  (1, 'patate-douce', 400::numeric, null, null),
  (2, 'lentilles-corail', 100::numeric, null, null),
  (3, 'lait-coco', 400::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'curry', 2::numeric, 'cc', null),
  (8, 'curcuma', 1::numeric, 'cc', null),
  (9, 'riz', 250::numeric, null, null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-de-legumes-d-hiver-au-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('ragout-de-pois-chiches-et-epinards-au-paprika-fume', 'recette', 'Ragoût de pois chiches et épinards au paprika fumé', 'vegetarien', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 10, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail dans l’huile, ajouter le paprika et le cumin.","Ajouter les pommes de terre en petits dés, les tomates et 30 cl d’eau. Saler et cuire 15 min.","Ajouter les pois chiches et les épinards, cuire 8 min.","Cuire les œufs durs 10 min. Servir le ragoût avec le riz et les œufs coupés en deux."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-chiches', 2::numeric, null, null),
  (1, 'epinards-surgeles', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'pomme-de-terre', 400::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 3::numeric, null, null),
  (6, 'paprika', 2::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'oeuf', 4::numeric, null, null),
  (9, 'riz', 200::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'ragout-de-pois-chiches-et-epinards-au-paprika-fume' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

commit;
