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

-- Données de départ cook4me : 248 ingrédients et 200 recettes.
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
  ('pain-burger', 'Pains à burger nature', 'Épicerie salée', 'piece', 0.45, 4, 'paquet de 4', false, false, null, 'pain', 'pains', null),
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
  ('choucroute', 'Choucroute cuite nature', 'Conserves et bocaux', 'g', 4.5, 800, 'sachet de 800 g', false, false, null, null, null, null),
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
values ('poulet-yassa-au-citron-et-aux-oignons', 'recette', 'Poulet yassa au citron et aux oignons', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 45, true, true, null, array[]::text[], '["Marinade : presser les citrons, mélanger le jus avec la moutarde, l’ail écrasé, le piment, le sel et le poivre. Émincer finement les oignons et les ajouter à la marinade avec le poulet. Laisser au moins 1 h au frais (idéalement toute une nuit).","Égoutter le poulet en gardant la marinade et les oignons. Le faire dorer 8 min dans 2 cs d’huile bien chaude dans une cocotte, sur toutes les faces, puis le réserver.","Dans la même cocotte, mettre le reste d’huile et les oignons égouttés. Les faire fondre 15 min à feu moyen en remuant souvent : ils doivent devenir dorés et confits, sans brûler.","Remettre le poulet, verser la marinade, le laurier, le bouillon émietté et 20 cl d’eau. Couvrir et laisser mijoter 30 min à feu doux.","Ajouter les olives et cuire encore 10 min à découvert pour faire réduire la sauce.","Pendant ce temps, rincer le riz et le cuire dans 1,5 fois son volume d’eau salée, à couvert, 12 min, puis le laisser gonfler 5 min hors du feu.","Goûter la sauce : elle doit être acidulée et légèrement piquante. Servir le poulet et les oignons sur le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'oignon', 4::numeric, null, null),
  (2, 'citron', 3::numeric, null, null),
  (3, 'moutarde', 2::numeric, 'cs', null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'laurier', 2::numeric, null, null),
  (6, 'piment', 0.5::numeric, 'cc', null),
  (7, 'olives-vertes', 80::numeric, null, null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'huile-neutre', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-yassa-au-citron-et-aux-oignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-tikka-masala', 'recette', 'Poulet tikka masala', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Couper le poulet en gros cubes. Le mélanger avec la spécialité au soja, la moitié du garam masala, le curcuma, le paprika, 1 gousse d’ail râpée et ½ cc de sel. Laisser mariner 30 min (ou la veille au frigo).","Faire chauffer 2 cs d’huile dans une grande poêle à feu vif. Saisir le poulet en deux fois, 4 min par fournée, pour qu’il soit bien coloré. Réserver.","Baisser le feu, ajouter le reste d’huile, les oignons hachés finement et cuire 8 min. Ajouter le gingembre râpé, le reste d’ail, le cumin et le reste de garam masala ; remuer 1 min jusqu’à ce que ça sente bon.","Ajouter le concentre de tomate, cuire 1 min, puis les tomates concassées. Laisser compoter 10 min.","Remettre le poulet avec son jus, verser la crème de riz et mijoter 10 min à feu doux. Rectifier le sel.","Cuire le riz basmati rincé dans 1,5 fois son volume d’eau, 12 min à couvert, puis 5 min de repos.","Servir parsemé de coriandre ciselée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 650::numeric, null, null),
  (1, 'soja-nature', 150::numeric, null, null),
  (2, 'garam-masala', 3::numeric, 'cc', null),
  (3, 'curcuma', 1::numeric, 'cc', null),
  (4, 'paprika', 2::numeric, 'cc', null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'gingembre', 20::numeric, null, null),
  (7, 'ail', 3::numeric, null, null),
  (8, 'oignon', 2::numeric, null, null),
  (9, 'tomates-concassees', 1::numeric, null, null),
  (10, 'concentre-tomate', 30::numeric, null, null),
  (11, 'creme-riz', 200::numeric, null, null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'riz', 300::numeric, null, null),
  (14, 'huile-neutre', 3::numeric, 'cs', null),
  (15, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-tikka-masala' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-korma-aux-noix-de-cajou-et-riz-complet', 'recette', 'Poulet korma aux noix de cajou et riz complet', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 40, true, true, null, array['mixeur']::text[], '["Mettre le riz complet à cuire : rincer, couvrir de 2,5 fois son volume d’eau salée et cuire 30 à 35 min à couvert.","Faire tremper 40 g de noix de cajou 10 min dans de l’eau chaude, puis les mixer avec le lait de coco jusqu’à obtenir une crème lisse. Concasser le reste des noix.","Faire fondre les oignons émincés 8 min dans l’huile à feu moyen, sans trop colorer. Ajouter l’ail, le gingembre râpé et toutes les épices, remuer 1 min.","Ajouter le poulet en morceaux et le cuire 5 min en remuant pour qu’il soit enrobé d’épices.","Verser la crème de cajou, saler et laisser mijoter 15 min à feu doux, à couvert.","Hors du feu, incorporer la spécialité au soja et les pousses d’épinards : elles tombent en 1 min.","Servir avec le riz complet et les noix de cajou concassées grillées 2 min à sec dans une poêle."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'noix-cajou', 60::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'gingembre', 15::numeric, null, null),
  (5, 'garam-masala', 2::numeric, 'cc', null),
  (6, 'cardamome', 0.5::numeric, 'cc', null),
  (7, 'curcuma', 1::numeric, 'cc', null),
  (8, 'cannelle', 0.5::numeric, 'cc', null),
  (9, 'lait-coco', 400::numeric, null, null),
  (10, 'soja-nature', 100::numeric, null, null),
  (11, 'epinards-frais', 100::numeric, null, null),
  (12, 'riz-complet', 280::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-korma-aux-noix-de-cajou-et-riz-complet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pilons-de-poulet-laques-miel-et-sesame-riz-et-brocoli', 'recette', 'Pilons de poulet laqués miel et sésame, riz et brocoli', 'viande', 'roti-four', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Mélanger la sauce soja, le miel, l’ail et le gingembre râpés, le vinaigre de riz et l’huile de sésame.","Entailler les pilons en 2 ou 3 endroits, les mettre dans un plat et les enrober de la moitié de la sauce. Laisser mariner 15 min si possible.","Enfourner 20 min, retourner les pilons, badigeonner du reste de sauce et cuire encore 20 min : ils doivent être bien laqués et le jus doit couler clair quand on pique près de l’os.","Pendant ce temps, cuire le riz. Couper le brocoli en fleurettes, les faire sauter 5 min dans l’huile neutre avec 3 cs d’eau, à couvert, pour qu’ils restent croquants.","Parsemer les pilons de sésame et d’oignon nouveau émincé à la sortie du four.","Servir avec le riz, le brocoli et le jus de cuisson du plat."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-pilon', 1200::numeric, null, null),
  (1, 'sauce-soja', 4::numeric, 'cs', null),
  (2, 'miel', 2::numeric, 'cs', null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'gingembre', 15::numeric, null, null),
  (5, 'vinaigre-riz', 1::numeric, 'cs', null),
  (6, 'graines-sesame', 2::numeric, 'cs', null),
  (7, 'brocoli', 500::numeric, null, null),
  (8, 'riz', 300::numeric, null, null),
  (9, 'oignon-nouveau', 2::numeric, null, null),
  (10, 'huile-sesame', 1::numeric, 'cs', null),
  (11, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pilons-de-poulet-laques-miel-et-sesame-riz-et-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-au-cidre-et-aux-pommes-puree-de-celeri', 'recette', 'Poulet au cidre et aux pommes, purée de céleri', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 45, true, true, null, array[]::text[], '["Saler et poivrer le poulet. Le faire dorer côté peau 6 min dans 1 cs d’huile, dans une cocotte, puis 3 min de l’autre côté. Réserver et retirer l’excès de gras.","Faire revenir les échalotes émincées et les champignons en quartiers 5 min. Ajouter une pomme coupée en dés et le thym.","Déglacer au cidre en grattant le fond, remettre le poulet, couvrir et mijoter 30 min à feu doux.","Purée : éplucher le céleri-rave et les pommes de terre, les couper en cubes et les cuire 20 min dans l’eau salée. Égoutter, écraser avec le lait chaud, 2 cs d’huile, la muscade, du sel et du poivre.","Couper les 2 autres pommes en quartiers et les dorer 5 min à la poêle sans matière grasse.","Sortir le poulet, ajouter la crème de riz et la moutarde dans la cocotte et faire réduire 5 min jusqu’à ce que la sauce nappe la cuillère.","Servir le poulet nappé de sauce, avec les quartiers de pomme et la purée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'pomme', 3::numeric, null, null),
  (2, 'echalote', 3::numeric, null, null),
  (3, 'champignon', 250::numeric, null, null),
  (4, 'cidre', 330::numeric, null, null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cs', null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'celeri-rave', 500::numeric, null, null),
  (9, 'pomme-de-terre', 500::numeric, null, null),
  (10, 'lait-sans-lactose', 150::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null),
  (14, 'muscade', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-cidre-et-aux-pommes-puree-de-celeri' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-thai-au-curry-vert-et-legumes-croquants', 'recette', 'Poulet thaï au curry vert et légumes croquants', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Cuire le riz. Couper le poulet en lamelles, la courgette en demi-rondelles et les haricots en tronçons. Écraser la citronnelle avec le plat d’un couteau.","Faire chauffer l’huile dans un wok, ajouter la pâte de curry et la faire revenir 1 min. Verser le tiers du lait de coco et cuire 2 min jusqu’à ce que l’huile perle en surface.","Ajouter le poulet et le cuire 4 min en remuant.","Verser le reste du lait de coco, 10 cl d’eau, la citronnelle, la sauce poisson et la cassonade. Ajouter les haricots verts et cuire 8 min.","Ajouter la courgette et cuire 4 min : les légumes doivent rester croquants.","Retirer la citronnelle, ajouter le jus du citron vert et goûter : la sauce doit être à la fois salée, sucrée et acidulée.","Servir sur le riz avec les feuilles de basilic."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'pate-curry-vert', 2::numeric, 'cs', null),
  (2, 'lait-coco', 400::numeric, null, null),
  (3, 'haricots-verts', 300::numeric, null, null),
  (4, 'courgette', 300::numeric, null, null),
  (5, 'citronnelle', 1::numeric, null, null),
  (6, 'sauce-poisson', 2::numeric, 'cs', null),
  (7, 'cassonade', 1::numeric, 'cc', null),
  (8, 'citron-vert', 1::numeric, null, null),
  (9, 'basilic', 0.5::numeric, null, null),
  (10, 'riz', 300::numeric, null, null),
  (11, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-thai-au-curry-vert-et-legumes-croquants' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('fajitas-de-poulet-guacamole-et-mais', 'recette', 'Fajitas de poulet, guacamole et maïs', 'viande', 'wrap', 'tortillas', array['printemps', 'ete']::text[], 4, 25, 15, true, true, null, array['micro-ondes']::text[], '["Couper le poulet en lanières. Le mélanger avec le cumin, le paprika fumé, l’origan, l’ail râpé, le jus d’½ citron vert, 2 cs d’huile et ½ cc de sel. Laisser 15 min.","Guacamole : écraser les avocats à la fourchette avec le jus d’1 citron vert, un peu de coriandre ciselée et une pincée de sel. Couvrir au contact avec un film.","Couper les tomates en petits dés et la salade en lanières. Égoutter le maïs.","Faire chauffer une grande poêle à feu vif avec le reste d’huile. Saisir les oignons rouges en lamelles 3 min, puis ajouter le poulet et cuire 6 à 7 min en remuant : il doit être doré. Ajouter le maïs 1 min.","Réchauffer les tortillas 20 s chacune dans une poêle sèche (ou 30 s au micro-ondes sous un torchon humide).","Chacun garnit ses tortillas : guacamole, poulet, salade, tomates, coriandre et un filet de citron vert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 550::numeric, null, null),
  (1, 'tortilla', 8::numeric, null, null),
  (2, 'oignon-rouge', 2::numeric, null, null),
  (3, 'mais', 1::numeric, null, null),
  (4, 'avocat', 2::numeric, null, null),
  (5, 'citron-vert', 2::numeric, null, null),
  (6, 'tomate', 200::numeric, null, null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'paprika-fume', 2::numeric, 'cc', null),
  (10, 'origan', 1::numeric, 'cc', null),
  (11, 'ail', 1::numeric, null, null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'huile-olive', 3::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'fajitas-de-poulet-guacamole-et-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-shawarma-pitas-et-sauce-tahini', 'recette', 'Poulet shawarma, pitas et sauce tahini', 'viande', 'wrap', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, true, true, null, array['four']::text[], '["Désosser le poulet si besoin et le couper en lanières. Le mélanger avec les épices, 2 gousses d’ail râpées, le jus d’1 citron, 2 cs d’huile et le sel. Laisser mariner au moins 30 min.","Sauce : mélanger le tahini avec le jus du 2e citron, la dernière gousse d’ail râpée, une pincée de sel, puis 6 à 8 cs d’eau froide, petit à petit, jusqu’à obtenir une sauce lisse et coulante.","Préchauffer le four à 220 °C. Étaler le poulet sur une plaque avec le reste d’huile et cuire 20 à 25 min, en remuant à mi-cuisson, jusqu’à ce que les bords soient grillés.","Couper le concombre et les tomates en dés, l’oignon rouge en fines lamelles, ciseler le persil. Mélanger avec une pincée de sel.","Réchauffer les pitas 2 min au four.","Garnir les pitas de poulet, de crudités et napper de sauce tahini."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 800::numeric, null, null),
  (1, 'pain-pita', 6::numeric, null, null),
  (2, 'cumin', 2::numeric, 'cc', null),
  (3, 'paprika', 2::numeric, 'cc', null),
  (4, 'curcuma', 1::numeric, 'cc', null),
  (5, 'cannelle', 0.5::numeric, 'cc', null),
  (6, 'ail', 3::numeric, null, null),
  (7, 'citron', 2::numeric, null, null),
  (8, 'tahini', 60::numeric, null, null),
  (9, 'concombre', 1::numeric, null, null),
  (10, 'tomate', 300::numeric, null, null),
  (11, 'oignon-rouge', 1::numeric, null, null),
  (12, 'persil', 0.5::numeric, null, null),
  (13, 'huile-olive', 3::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-shawarma-pitas-et-sauce-tahini' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-cesar-au-poulet-et-croutons-maison', 'recette', 'Salade César au poulet et croûtons maison', 'viande', 'salade', 'pain', array['printemps', 'ete']::text[], 4, 25, 15, true, false, null, array[]::text[], '["Croûtons : couper le pain en dés, les mélanger avec 2 cs d’huile et 1 gousse d’ail écrasée. Les dorer 8 min à la poêle en remuant.","Saler et poivrer les filets de poulet. Les cuire 6 min de chaque côté dans 1 cs d’huile à feu moyen. Les laisser reposer 5 min puis les trancher.","Sauce : cuire l’œuf 1 min dans l’eau bouillante (il reste très coulant), le casser dans un bol. Ajouter la moutarde, la 2e gousse d’ail râpée, le jus du citron, la sauce poisson (elle remplace l’anchois), 20 g de parmesan et le poivre. Fouetter en versant 4 cs d’huile en filet.","Laver et essorer la salade, la couper en gros morceaux. Couper les tomates cerises en deux.","Mélanger la salade avec la sauce, ajouter le poulet, les tomates, les croûtons et le reste de parmesan en copeaux."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 500::numeric, null, null),
  (1, 'salade', 2::numeric, null, null),
  (2, 'pain-campagne', 150::numeric, null, null),
  (3, 'parmesan', 50::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'oeuf', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cc', null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'sauce-poisson', 1::numeric, 'cc', null),
  (10, 'huile-olive', 7::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-cesar-au-poulet-et-croutons-maison' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-chasseur-pommes-de-terre-persillees', 'recette', 'Poulet chasseur, pommes de terre persillées', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 45, true, true, null, array[]::text[], '["Saler, poivrer et fariner légèrement le poulet. Le faire dorer 8 min dans 2 cs d’huile dans une cocotte. Réserver.","Faire revenir les échalotes émincées et les champignons en lamelles 5 min. Ajouter l’ail et le concentré de tomate, remuer 1 min.","Déglacer au vin blanc et laisser réduire 2 min. Ajouter les tomates, le thym et le laurier, puis remettre le poulet.","Couvrir et laisser mijoter 35 min à feu doux.","Pendant ce temps, cuire les pommes de terre coupées en morceaux 15 min à l’eau salée. Les égoutter et les faire dorer 5 min dans 1 cs d’huile avec la moitié du persil haché.","Parsemer le poulet du reste de persil et servir avec les pommes de terre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'champignon', 300::numeric, null, null),
  (2, 'echalote', 3::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'vin-blanc', 200::numeric, null, null),
  (6, 'concentre-tomate', 20::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'laurier', 1::numeric, null, null),
  (9, 'persil', 0.5::numeric, null, null),
  (10, 'pomme-de-terre', 900::numeric, null, null),
  (11, 'farine', 1::numeric, 'cs', null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-chasseur-pommes-de-terre-persillees' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('kasha-au-poulet-champignons-et-oignons', 'recette', 'Kasha au poulet, champignons et oignons', 'viande', 'poelee', 'sarrasin', array['automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Faire griller le sarrasin à sec 3 min dans une casserole en remuant : il doit sentir la noisette.","Verser 50 cl d’eau bouillante avec le bouillon émietté, couvrir et cuire 12 min à feu doux jusqu’à absorption. Laisser gonfler 5 min.","Pendant ce temps, faire revenir les oignons émincés et la carotte râpée 6 min dans 2 cs d’huile.","Ajouter les champignons en lamelles et l’ail, cuire 6 min à feu vif pour qu’ils dorent.","Ajouter le poulet en dés et le paprika, cuire 6 min. Saler et poivrer.","Mélanger avec le sarrasin. Servir avec une cuillerée de spécialité au soja mélangée à l’aneth haché et au reste d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 500::numeric, null, null),
  (1, 'sarrasin', 250::numeric, null, null),
  (2, 'champignon', 400::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'bouillon', 1::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'aneth', 0.5::numeric, null, null),
  (9, 'soja-nature', 150::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'kasha-au-poulet-champignons-et-oignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('brochettes-de-dinde-au-citron-et-orzo-a-la-tomate', 'recette', 'Brochettes de dinde au citron et orzo à la tomate', 'viande', 'brochettes', 'pâtes', array['printemps', 'ete']::text[], 4, 25, 20, true, true, null, array[]::text[], '["Couper la dinde en cubes de 3 cm. Les mélanger avec le zeste et le jus d’1 citron, l’origan, l’ail râpé, 3 cs d’huile, le sel et le poivre. Laisser 20 min.","Couper la courgette en rondelles épaisses et l’oignon rouge en quartiers. Monter les brochettes en alternant dinde et légumes.","Orzo : faire revenir l’orzo 1 min dans 1 cs d’huile, ajouter le coulis et 50 cl d’eau salée chaude. Cuire 10 min en remuant souvent, comme des pâtes qui absorbent leur sauce.","Cuire les brochettes 10 à 12 min dans une poêle-gril ou une poêle bien chaude avec le reste d’huile, en les tournant régulièrement.","Servir l’orzo parsemé de feta émiettée et de basilic, avec les brochettes et des quartiers du 2e citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 600::numeric, null, null),
  (1, 'citron', 2::numeric, null, null),
  (2, 'origan', 2::numeric, 'cc', null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'courgette', 300::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'orzo', 280::numeric, null, null),
  (7, 'coulis-tomate', 300::numeric, null, null),
  (8, 'feta', 100::numeric, null, null),
  (9, 'basilic', 0.5::numeric, null, null),
  (10, 'huile-olive', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'brochettes-de-dinde-au-citron-et-orzo-a-la-tomate' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('escalopes-de-dinde-panees-puree-de-patate-douce-et-haricots-verts', 'recette', 'Escalopes de dinde panées, purée de patate douce et haricots verts', 'viande', 'poelee', 'patate douce', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 25, true, true, null, array[]::text[], '["Purée : éplucher les patates douces, les couper en cubes et les cuire 15 min à l’eau salée. Égoutter, écraser avec le lait chaud, du sel et du poivre.","Cuire les haricots verts 8 min à l’eau bouillante salée, les égoutter.","Aplatir les escalopes au rouleau entre deux feuilles de papier cuisson pour qu’elles aient la même épaisseur. Saler et poivrer.","Préparer trois assiettes : farine ; œufs battus ; chapelure mélangée au parmesan et au paprika. Passer chaque escalope dans la farine, l’œuf puis la chapelure en appuyant bien.","Cuire les escalopes 3 à 4 min de chaque côté dans l’huile chaude à feu moyen, en deux fois. Les égoutter sur du papier absorbant.","Servir avec la purée, les haricots verts et des quartiers de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 550::numeric, null, null),
  (1, 'oeuf', 2::numeric, null, null),
  (2, 'farine', 40::numeric, null, null),
  (3, 'chapelure', 80::numeric, null, null),
  (4, 'parmesan', 30::numeric, null, null),
  (5, 'patate-douce', 800::numeric, null, null),
  (6, 'haricots-verts', 400::numeric, null, null),
  (7, 'citron', 1::numeric, null, null),
  (8, 'lait-sans-lactose', 100::numeric, null, null),
  (9, 'paprika', 1::numeric, 'cc', null),
  (10, 'huile-neutre', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'escalopes-de-dinde-panees-puree-de-patate-douce-et-haricots-verts' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saute-de-dinde-aux-abricots-et-ras-el-hanout-semoule', 'recette', 'Sauté de dinde aux abricots et ras el hanout, semoule', 'viande', 'saute', 'semoule', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Couper la dinde en cubes, les abricots en deux et les carottes en rondelles.","Dorer la dinde 5 min dans 2 cs d’huile dans une sauteuse, la réserver.","Faire fondre les oignons émincés 5 min, ajouter les épices et remuer 1 min.","Ajouter les carottes, les abricots, le miel, le bouillon émietté et 40 cl d’eau. Couvrir et cuire 15 min.","Remettre la dinde avec les pois chiches égouttés et cuire 8 min à découvert pour réduire la sauce.","Semoule : verser le même volume d’eau bouillante salée sur la semoule avec 1 cs d’huile, couvrir 5 min puis égrainer à la fourchette.","Servir parsemé d’amandes grillées à sec et de coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 600::numeric, null, null),
  (1, 'abricots-secs', 120::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'carotte', 300::numeric, null, null),
  (4, 'pois-chiches', 1::numeric, null, null),
  (5, 'ras-el-hanout', 2::numeric, 'cc', null),
  (6, 'cannelle', 0.5::numeric, 'cc', null),
  (7, 'miel', 1::numeric, 'cs', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'amandes', 30::numeric, null, null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'semoule', 280::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saute-de-dinde-aux-abricots-et-ras-el-hanout-semoule' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('magret-de-canard-sauce-a-l-orange-et-puree-de-patate-douce', 'recette', 'Magret de canard, sauce à l’orange et purée de patate douce', 'viande', 'grillade', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 30, true, true, null, array[]::text[], '["Sortir les magrets 20 min avant. Quadriller la peau au couteau sans entailler la chair. Saler et poivrer.","Purée : cuire les patates douces en cubes 15 min à l’eau salée, écraser avec le lait chaud, la cannelle, du sel et du poivre.","Poser les magrets côté peau dans une poêle froide, puis allumer à feu moyen : cuire 10 à 12 min en retirant la graisse au fur et à mesure (la garder pour des pommes de terre sautées).","Retourner les magrets et cuire 4 min côté chair pour une cuisson rosée. Les envelopper dans du papier aluminium et laisser reposer 8 min.","Sauce : vider la poêle, verser le jus de 2 oranges, le miel et le vinaigre balsamique. Réduire 4 min jusqu’à ce que ce soit sirupeux. Ajouter le jus de repos des magrets.","Cuire les haricots verts 8 min à l’eau salée.","Trancher les magrets, napper de sauce, servir avec la purée, les haricots et des suprêmes de la 3e orange."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'canard-magret', 800::numeric, null, null),
  (1, 'orange', 3::numeric, null, null),
  (2, 'miel', 1::numeric, 'cs', null),
  (3, 'vinaigre-balsamique', 2::numeric, 'cs', null),
  (4, 'patate-douce', 800::numeric, null, null),
  (5, 'haricots-verts', 300::numeric, null, null),
  (6, 'lait-sans-lactose', 100::numeric, null, null),
  (7, 'cannelle', 1::numeric, 'pincee', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'magret-de-canard-sauce-a-l-orange-et-puree-de-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('parmentier-de-canard-confit', 'recette', 'Parmentier de canard confit', 'viande', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 30, 30, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Réchauffer les cuisses 10 min au four pour faire fondre la graisse.","Éplucher les pommes de terre et les cuire 20 min à l’eau salée. Les écraser avec le lait chaud, 2 cs de graisse de canard, la muscade et du poivre.","Retirer la peau et les os du canard, effilocher la chair.","Faire revenir les échalotes et l’ail hachés 3 min dans 1 cs de graisse de canard, ajouter la chair effilochée et le persil haché. Mélanger.","Étaler le canard dans le plat, couvrir de purée, lisser et parsemer de chapelure. Enfourner 20 à 25 min jusqu’à ce que le dessus soit doré.","Servir avec la salade assaisonnée de vinaigre, moutarde et huile d’olive."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'canard-confit', 4::numeric, null, null),
  (1, 'pomme-de-terre', 1200::numeric, null, null),
  (2, 'echalote', 3::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'lait-sans-lactose', 250::numeric, null, null),
  (5, 'persil', 0.5::numeric, null, null),
  (6, 'chapelure', 30::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'salade', 1::numeric, null, null),
  (9, 'vinaigre', 1::numeric, 'cs', null),
  (10, 'moutarde', 1::numeric, 'cc', null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'parmentier-de-canard-confit' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lapin-a-la-moutarde-et-tagliatelles', 'recette', 'Lapin à la moutarde et tagliatelles', 'viande', 'mijote', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 60, true, true, null, array[]::text[], '["Badigeonner les cuisses de lapin de moutarde de Dijon, saler et poivrer.","Les dorer 8 min dans l’huile dans une cocotte, sur toutes les faces. Réserver.","Faire revenir les échalotes émincées et les champignons 5 min. Déglacer au vin blanc en grattant les sucs.","Remettre le lapin, ajouter 15 cl d’eau, le thym et le laurier. Couvrir et mijoter 50 min à feu doux : la chair doit se détacher facilement.","Retirer le lapin, ajouter la crème de riz et la moutarde à l’ancienne, faire réduire 5 min.","Cuire les tagliatelles selon le paquet, les égoutter et les mélanger avec un peu de sauce.","Servir le lapin nappé de sauce sur les tagliatelles, avec le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lapin-cuisse', 900::numeric, null, null),
  (1, 'moutarde', 3::numeric, 'cs', null),
  (2, 'moutarde-ancienne', 1::numeric, 'cs', null),
  (3, 'echalote', 3::numeric, null, null),
  (4, 'vin-blanc', 200::numeric, null, null),
  (5, 'creme-riz', 200::numeric, null, null),
  (6, 'thym', 1::numeric, 'cc', null),
  (7, 'laurier', 1::numeric, null, null),
  (8, 'champignon', 250::numeric, null, null),
  (9, 'tagliatelles', 300::numeric, null, null),
  (10, 'persil', 0.5::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lapin-a-la-moutarde-et-tagliatelles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boeuf-aux-carottes', 'recette', 'Bœuf aux carottes', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 150, true, true, null, array[]::text[], '["Couper le bœuf en cubes de 4 cm, l’éponger et le saler. Le saisir en deux fois dans l’huile très chaude, dans une cocotte, jusqu’à ce qu’il soit bien bruni. Réserver.","Faire revenir les oignons en quartiers 5 min. Ajouter l’ail et le concentré de tomate, puis saupoudrer de farine et remuer 1 min.","Déglacer au vin blanc, ajouter 60 cl d’eau, le bouillon émietté, le thym et le laurier. Remettre la viande.","Couvrir et laisser mijoter 1 h 30 à feu très doux.","Ajouter les carottes en grosses rondelles et cuire encore 45 min.","Ajouter les pommes de terre en gros morceaux pour les 25 dernières minutes. Vérifier que la viande se coupe à la cuillère.","Parsemer de persil et servir."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 900::numeric, null, null),
  (1, 'carotte', 800::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'vin-blanc', 200::numeric, null, null),
  (5, 'bouillon', 1::numeric, null, null),
  (6, 'concentre-tomate', 20::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'laurier', 2::numeric, null, null),
  (9, 'pomme-de-terre', 600::numeric, null, null),
  (10, 'persil', 0.5::numeric, null, null),
  (11, 'farine', 1::numeric, 'cs', null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-aux-carottes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('joues-de-boeuf-confites-au-vin-rouge-polenta-cremeuse', 'recette', 'Joues de bœuf confites au vin rouge, polenta crémeuse', 'viande', 'mijote', 'polenta', array['hiver']::text[], 4, 25, 180, true, true, null, array['four']::text[], '["Parer les joues (retirer les grosses parties nerveuses) et les couper en 2 ou 3 morceaux. Saler et poivrer.","Les saisir dans l’huile très chaude dans une cocotte, en plusieurs fois, 3 min par face. Réserver.","Faire revenir les oignons, les carottes en rondelles et l’ail 5 min. Ajouter le concentré de tomate.","Verser le vin, 20 cl d’eau, le zeste de l’orange en larges bandes, le thym et le laurier. Remettre les joues, porter à frémissement.","Couvrir et cuire 3 h à feu très doux (ou 3 h au four à 150 °C) : les joues doivent être fondantes. Retirer le couvercle les 20 dernières minutes pour réduire la sauce.","Polenta : porter à ébullition le lait et 60 cl d’eau salée, verser la polenta en pluie en fouettant, cuire 5 min en remuant. Ajouter le parmesan.","Servir les joues et leur sauce sur la polenta."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-joue', 1000::numeric, null, null),
  (1, 'vin-rouge', 500::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'concentre-tomate', 30::numeric, null, null),
  (6, 'orange', 1::numeric, null, null),
  (7, 'laurier', 2::numeric, null, null),
  (8, 'thym', 1::numeric, 'cc', null),
  (9, 'polenta', 250::numeric, null, null),
  (10, 'lait-sans-lactose', 400::numeric, null, null),
  (11, 'parmesan', 40::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'joues-de-boeuf-confites-au-vin-rouge-polenta-cremeuse' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boeuf-bulgogi-riz-et-concombre-marine', 'recette', 'Bœuf bulgogi, riz et concombre mariné', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 15, true, true, null, array[]::text[], '["Marinade : râper la poire, l’ail et le gingembre, mélanger avec la sauce soja, la cassonade et l’huile de sésame. Y mettre le bœuf au moins 30 min.","Concombre : le couper en fines rondelles, ajouter le vinaigre de riz, une pincée de sel et le piment. Réserver au frais.","Cuire le riz.","Faire chauffer une grande poêle à feu très vif. Saisir l’oignon émincé et la carotte en julienne 3 min.","Ajouter le bœuf égoutté et le cuire 3 à 4 min en remuant, puis verser la marinade et faire réduire 2 min pour laquer la viande.","Servir sur le riz, parsemer d’oignon nouveau et de sésame, avec le concombre mariné."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-emince', 600::numeric, null, null),
  (1, 'sauce-soja', 5::numeric, 'cs', null),
  (2, 'poire', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 15::numeric, null, null),
  (5, 'cassonade', 1::numeric, 'cs', null),
  (6, 'huile-sesame', 2::numeric, 'cs', null),
  (7, 'oignon', 1::numeric, null, null),
  (8, 'carotte', 200::numeric, null, null),
  (9, 'oignon-nouveau', 3::numeric, null, null),
  (10, 'graines-sesame', 1::numeric, 'cs', null),
  (11, 'concombre', 1::numeric, null, null),
  (12, 'vinaigre-riz', 3::numeric, 'cs', null),
  (13, 'riz', 300::numeric, null, null),
  (14, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-bulgogi-riz-et-concombre-marine' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boeuf-loc-lac-et-riz-a-la-tomate', 'recette', 'Bœuf loc lac et riz à la tomate', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, true, true, null, array[]::text[], '["Couper le bœuf en cubes de 2 cm. Le mélanger avec la sauce soja, la sauce poisson, la cassonade et 2 gousses d’ail hachées. Laisser 20 min.","Riz à la tomate : faire revenir la dernière gousse d’ail et le concentré de tomate dans 1 cs d’huile, ajouter le riz rincé, remuer, puis 45 cl d’eau salée. Couvrir et cuire 12 min.","Sauce : mélanger le jus des citrons verts avec le poivre et une pincée de sel.","Couper les tomates en rondelles, l’oignon rouge en fines lamelles et disposer sur la salade.","Saisir le bœuf à feu très vif dans le reste d’huile, en deux fois, 2 min par fournée : il doit rester rosé à l’intérieur.","Servir le bœuf sur les crudités avec le riz, chacun trempe les morceaux dans la sauce citron-poivre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-steak', 600::numeric, null, null),
  (1, 'sauce-soja', 3::numeric, 'cs', null),
  (2, 'sauce-poisson', 1::numeric, 'cs', null),
  (3, 'cassonade', 1::numeric, 'cs', null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'tomate', 300::numeric, null, null),
  (7, 'concentre-tomate', 20::numeric, null, null),
  (8, 'salade', 1::numeric, null, null),
  (9, 'citron-vert', 2::numeric, null, null),
  (10, 'poivre', 1::numeric, 'cc', null),
  (11, 'riz', 300::numeric, null, null),
  (12, 'huile-neutre', 3::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-loc-lac-et-riz-a-la-tomate' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pho-au-boeuf-soupe-vietnamienne', 'recette', 'Pho au bœuf (soupe vietnamienne)', 'viande', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 20, 45, true, true, null, array[]::text[], '["Couper les oignons en deux et le gingembre en tranches. Les faire noircir 5 min à sec dans une casserole, face coupée vers le bas : c’est ce qui donne le goût fumé du bouillon.","Ajouter 2 L d’eau, les cubes de bouillon, la badiane, la cannelle, la sauce poisson et la cassonade. Laisser frémir 40 min, puis filtrer.","Mettre le bœuf 20 min au congélateur pour le trancher très finement.","Faire tremper les nouilles 10 min dans l’eau chaude (ou selon le paquet), les égoutter et les répartir dans les bols.","Disposer les tranches de bœuf crues sur les nouilles et verser le bouillon bouillant : il cuit la viande.","Servir avec les pousses de soja, l’oignon nouveau, les herbes, des quartiers de citron vert et le piment à part."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-steak', 400::numeric, null, null),
  (1, 'nouilles-riz', 250::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'gingembre', 40::numeric, null, null),
  (4, 'badiane', 3::numeric, null, null),
  (5, 'cannelle', 0.5::numeric, 'cc', null),
  (6, 'bouillon', 2::numeric, null, null),
  (7, 'sauce-poisson', 3::numeric, 'cs', null),
  (8, 'cassonade', 1::numeric, 'cc', null),
  (9, 'germes-soja', 200::numeric, null, null),
  (10, 'oignon-nouveau', 3::numeric, null, null),
  (11, 'coriandre', 1::numeric, null, null),
  (12, 'basilic', 0.5::numeric, null, null),
  (13, 'citron-vert', 2::numeric, null, null),
  (14, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pho-au-boeuf-soupe-vietnamienne' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('keftas-d-agneau-a-la-menthe-boulgour-et-salade-de-concombre', 'recette', 'Keftas d’agneau à la menthe, boulgour et salade de concombre', 'viande', 'boulettes', 'boulgour', array['printemps', 'ete']::text[], 4, 25, 20, true, true, null, array[]::text[], '["Mélanger l’agneau avec l’oignon râpé et bien égoutté, la moitié de la menthe et le persil hachés, les épices et ¾ cc de sel. Former 16 boulettes allongées.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée, couvrir et laisser gonfler 5 min.","Salade : couper le concombre et les tomates en dés, assaisonner avec le jus d’½ citron, 1 cs d’huile et une pincée de sel.","Sauce : mélanger la spécialité au soja avec l’ail râpé, le reste de menthe ciselée, une pincée de sel et le jus d’½ citron.","Cuire les keftas 8 à 10 min dans une poêle avec 2 cs d’huile, en les tournant pour qu’elles dorent de tous les côtés.","Servir les keftas sur le boulgour avec la salade et la sauce."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-hache', 500::numeric, null, null),
  (1, 'oignon', 1::numeric, null, null),
  (2, 'menthe', 1::numeric, null, null),
  (3, 'persil', 0.5::numeric, null, null),
  (4, 'cumin', 1::numeric, 'cc', null),
  (5, 'coriandre-moulue', 1::numeric, 'cc', null),
  (6, 'cannelle', 0.5::numeric, 'cc', null),
  (7, 'boulgour', 250::numeric, null, null),
  (8, 'concombre', 1::numeric, null, null),
  (9, 'tomate', 300::numeric, null, null),
  (10, 'soja-nature', 200::numeric, null, null),
  (11, 'citron', 1::numeric, null, null),
  (12, 'ail', 1::numeric, null, null),
  (13, 'huile-olive', 3::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'keftas-d-agneau-a-la-menthe-boulgour-et-salade-de-concombre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('burgers-maison-au-cheddar-et-potatoes-au-four', 'recette', 'Burgers maison au cheddar et potatoes au four', 'viande', 'burger', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 35, true, true, null, array['four']::text[], '["Préchauffer le four à 210 °C. Couper les pommes de terre en quartiers avec la peau, les mélanger avec l’huile, le paprika et ½ cc de sel. Cuire 35 min sur une plaque en les retournant à mi-cuisson.","Sauce : mélanger la moutarde, le concentré de tomate, le miel et 1 cs d’eau.","Former 4 steaks de 125 g un peu plus larges que les pains, en creusant légèrement le centre avec le pouce (ils ne gonflent pas à la cuisson). Saler et poivrer juste avant de cuire.","Cuire les steaks 3 min dans une poêle très chaude, les retourner, poser une tranche de cheddar et cuire encore 2 à 3 min avec un couvercle pour faire fondre.","Toaster les pains coupés en deux 1 min dans la poêle.","Monter les burgers : sauce, salade, steak, tomate, oignon rouge en rondelles, chapeau. Servir avec les potatoes."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache-15', 500::numeric, null, null),
  (1, 'pain-burger', 4::numeric, null, null),
  (2, 'cheddar', 80::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'tomate', 200::numeric, null, null),
  (5, 'salade', 0.5::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cs', null),
  (7, 'concentre-tomate', 1::numeric, 'cs', null),
  (8, 'miel', 1::numeric, 'cc', null),
  (9, 'pomme-de-terre', 900::numeric, null, null),
  (10, 'paprika', 1::numeric, 'cc', null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'burgers-maison-au-cheddar-et-potatoes-au-four' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cannellonis-boeuf-epinards-et-tomate', 'recette', 'Cannellonis bœuf, épinards et tomate', 'viande', 'lasagnes', 'pâtes', array['automne', 'hiver']::text[], 4, 35, 35, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Faire décongeler les épinards dans une casserole 5 min, puis les presser fortement pour retirer l’eau.","Faire revenir l’oignon et l’ail hachés dans l’huile 4 min. Ajouter le bœuf et cuire 6 min en l’émiettant. Ajouter les épinards, la muscade, le sel et le poivre.","Plonger les feuilles de lasagnes 2 min dans l’eau bouillante salée pour les assouplir, les poser sur un torchon.","Préchauffer le four à 190 °C. Mélanger le coulis avec l’origan et 10 cl d’eau, en verser le tiers au fond du plat.","Garnir chaque feuille d’une bande de farce et la rouler. Ranger les cannellonis serrés dans le plat, côté soudure en dessous.","Napper du reste de sauce, couvrir de mozzarella en morceaux et de parmesan. Cuire 30 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'boeuf-hache', 400::numeric, null, null),
  (2, 'epinards-surgeles', 400::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'coulis-tomate', 700::numeric, null, null),
  (6, 'origan', 1::numeric, 'cc', null),
  (7, 'mozzarella', 125::numeric, null, null),
  (8, 'parmesan', 40::numeric, null, null),
  (9, 'muscade', 1::numeric, 'pincee', null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cannellonis-boeuf-epinards-et-tomate' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('boeuf-stroganoff-a-la-creme-de-riz-et-tagliatelles', 'recette', 'Bœuf stroganoff à la crème de riz et tagliatelles', 'viande', 'poelee', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire les tagliatelles dans une grande casserole d’eau salée.","Saisir le bœuf à feu très vif dans 1 cs d’huile, en deux fois, 1 à 2 min : il doit rester rosé. Réserver.","Dans la même poêle, faire revenir les oignons émincés 5 min avec le reste d’huile, puis les champignons en lamelles et l’ail 6 min.","Ajouter le paprika, la moutarde et la crème de riz. Laisser épaissir 3 min.","Remettre le bœuf et son jus 1 min seulement pour le réchauffer. Ajouter le jus de citron, saler et poivrer.","Servir sur les tagliatelles, parsemé de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-emince', 600::numeric, null, null),
  (1, 'champignon', 400::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 1::numeric, null, null),
  (4, 'paprika', 2::numeric, 'cc', null),
  (5, 'moutarde', 1::numeric, 'cs', null),
  (6, 'creme-riz', 250::numeric, null, null),
  (7, 'citron', 0.5::numeric, null, null),
  (8, 'tagliatelles', 300::numeric, null, null),
  (9, 'persil', 0.5::numeric, null, null),
  (10, 'huile-neutre', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-stroganoff-a-la-creme-de-riz-et-tagliatelles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('daube-provencale-a-l-orange-et-aux-olives', 'recette', 'Daube provençale à l’orange et aux olives', 'viande', 'mijote', 'pâtes', array['automne', 'hiver']::text[], 4, 25, 180, true, true, null, array[]::text[], '["La veille (facultatif mais conseillé) : mettre le bœuf en gros cubes à mariner avec le vin, l’ail écrasé, les herbes, le laurier et le zeste de l’orange.","Égoutter la viande en gardant la marinade. Dorer les lardons dans une cocotte, ajouter l’huile et saisir la viande en plusieurs fois.","Ajouter les oignons et les carottes en rondelles, cuire 5 min.","Verser la marinade et les tomates, porter à ébullition et laisser bouillir 2 min.","Couvrir et mijoter 2 h 30 à feu très doux. Ajouter les olives et le jus de l’orange 20 min avant la fin.","Cuire les pâtes et les servir nappées de sauce, avec la viande."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-braiser', 900::numeric, null, null),
  (1, 'vin-rouge', 500::numeric, null, null),
  (2, 'carotte', 400::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'orange', 1::numeric, null, null),
  (6, 'olives-noires', 80::numeric, null, null),
  (7, 'tomates-concassees', 1::numeric, null, null),
  (8, 'herbes-provence', 2::numeric, 'cc', null),
  (9, 'laurier', 2::numeric, null, null),
  (10, 'lardons', 100::numeric, null, null),
  (11, 'pates', 300::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'daube-provencale-a-l-orange-et-aux-olives' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tacos-de-boeuf-aux-haricots-noirs-et-salsa-de-mais', 'recette', 'Tacos de bœuf aux haricots noirs et salsa de maïs', 'viande', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 20, true, true, null, array[]::text[], '["Salsa : mélanger le maïs égoutté, les tomates en dés, l’oignon rouge haché finement, la moitié de la coriandre, le jus d’1 citron vert et une pincée de sel.","Faire revenir l’oignon et l’ail hachés dans l’huile 4 min. Ajouter les épices et le concentré de tomate, remuer 1 min.","Ajouter le bœuf et cuire 6 min en l’émiettant.","Ajouter les haricots noirs rincés et 10 cl d’eau. Laisser mijoter 8 min en écrasant un peu de haricots pour lier. Saler.","Chauffer les tortillas dans une poêle sèche.","Garnir de viande, de salsa, de cheddar râpé et de coriandre. Servir avec des quartiers de citron vert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache', 400::numeric, null, null),
  (1, 'haricots-noirs', 1::numeric, null, null),
  (2, 'tortilla', 8::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'cumin', 2::numeric, 'cc', null),
  (6, 'paprika-fume', 2::numeric, 'cc', null),
  (7, 'origan', 1::numeric, 'cc', null),
  (8, 'concentre-tomate', 30::numeric, null, null),
  (9, 'mais', 1::numeric, null, null),
  (10, 'tomate', 200::numeric, null, null),
  (11, 'oignon-rouge', 1::numeric, null, null),
  (12, 'citron-vert', 2::numeric, null, null),
  (13, 'coriandre', 0.5::numeric, null, null),
  (14, 'cheddar', 80::numeric, null, null),
  (15, 'huile-olive', 2::numeric, 'cs', null),
  (16, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tacos-de-boeuf-aux-haricots-noirs-et-salsa-de-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pad-thai-au-poulet', 'recette', 'Pad thaï au poulet', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 15, true, true, null, array[]::text[], '["Faire tremper les nouilles dans l’eau tiède 20 min : elles doivent être souples mais encore fermes. Égoutter.","Sauce : mélanger la sauce poisson, la sauce soja, la cassonade, le concentré de tomate, le jus d’1 citron vert et 3 cs d’eau.","Faire chauffer le wok à feu vif avec 2 cs d’huile. Saisir le poulet en lamelles 4 min, réserver.","Faire revenir l’ail et le blanc des oignons nouveaux 1 min. Pousser sur le côté, casser les œufs et les brouiller 1 min.","Ajouter les nouilles et la sauce, mélanger 2 à 3 min jusqu’à ce que la sauce soit absorbée.","Remettre le poulet, ajouter les pousses de soja et le vert des oignons, mélanger 1 min.","Servir avec les cacahuètes concassées, la coriandre, le piment et le second citron vert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'nouilles-riz', 250::numeric, null, null),
  (2, 'oeuf', 2::numeric, null, null),
  (3, 'germes-soja', 200::numeric, null, null),
  (4, 'oignon-nouveau', 3::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'cacahuetes', 50::numeric, null, null),
  (7, 'sauce-poisson', 3::numeric, 'cs', null),
  (8, 'sauce-soja', 1::numeric, 'cs', null),
  (9, 'cassonade', 2::numeric, 'cs', null),
  (10, 'concentre-tomate', 1::numeric, 'cs', null),
  (11, 'citron-vert', 2::numeric, null, null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'piment', 1::numeric, 'pincee', null),
  (14, 'huile-neutre', 3::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pad-thai-au-poulet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('filet-mignon-en-croute-d-herbes-puree-de-celeri-et-carottes-roties', 'recette', 'Filet mignon en croûte d’herbes, purée de céleri et carottes rôties', 'viande', 'roti-four', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 35, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Couper les carottes en bâtonnets, les mélanger avec 1 cs d’huile, le miel et une pincée de sel, les étaler sur une plaque.","Saler et poivrer le filet mignon, le saisir 5 min dans 1 cs d’huile sur toutes les faces.","Mélanger la chapelure, le persil haché, le thym, l’ail râpé et 1 cs d’huile. Badigeonner le filet de moutarde et presser la croûte dessus.","Enfourner le filet avec les carottes pendant 20 à 25 min : la viande doit atteindre 65 °C à l’intérieur, encore légèrement rosée.","Purée : cuire le céleri-rave et les pommes de terre en cubes 20 min à l’eau salée, écraser avec le lait chaud, 1 cs d’huile, sel et poivre.","Laisser reposer la viande 5 min sous une feuille d’aluminium avant de la trancher. Servir avec la purée et les carottes."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-filet-mignon', 600::numeric, null, null),
  (1, 'moutarde', 1::numeric, 'cs', null),
  (2, 'persil', 0.5::numeric, null, null),
  (3, 'thym', 1::numeric, 'cc', null),
  (4, 'chapelure', 40::numeric, null, null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'celeri-rave', 500::numeric, null, null),
  (7, 'pomme-de-terre', 400::numeric, null, null),
  (8, 'carotte', 500::numeric, null, null),
  (9, 'miel', 1::numeric, 'cs', null),
  (10, 'lait-sans-lactose', 150::numeric, null, null),
  (11, 'huile-olive', 4::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'filet-mignon-en-croute-d-herbes-puree-de-celeri-et-carottes-roties' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('porc-a-l-ananas-aigre-doux-riz', 'recette', 'Porc à l’ananas aigre-doux, riz', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, true, true, null, array[]::text[], '["Couper le porc en cubes et les rouler dans 1 cs de Maïzena. Couper l’ananas en morceaux, la carotte en fines rondelles, la courgette en dés et l’oignon en pétales.","Sauce : mélanger le vinaigre, le concentré, la cassonade, la sauce soja, 1 cs de Maïzena et 10 cl d’eau.","Cuire le riz.","Saisir le porc 5 min à feu vif dans 2 cs d’huile, dans un wok. Réserver.","Faire sauter l’oignon, la carotte, l’ail et le gingembre 3 min dans le reste d’huile, puis la courgette et l’ananas 3 min.","Verser la sauce, remettre le porc et cuire 2 min jusqu’à ce que la sauce épaississe et devienne brillante.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-filet-mignon', 500::numeric, null, null),
  (1, 'ananas', 0.5::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'courgette', 250::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'vinaigre-riz', 3::numeric, 'cs', null),
  (8, 'concentre-tomate', 2::numeric, 'cs', null),
  (9, 'cassonade', 2::numeric, 'cs', null),
  (10, 'sauce-soja', 3::numeric, 'cs', null),
  (11, 'maizena', 2::numeric, 'cs', null),
  (12, 'riz', 300::numeric, null, null),
  (13, 'huile-neutre', 3::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'porc-a-l-ananas-aigre-doux-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('travers-de-porc-laques-et-potatoes', 'recette', 'Travers de porc laqués et potatoes', 'viande', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 90, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 160 °C. Mélanger la sauce soja, le miel, le concentré, l’ail râpé, le paprika fumé et le cinq-épices.","Badigeonner les travers de la moitié de la sauce, les mettre dans un plat, couvrir de papier aluminium et cuire 1 h.","Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile et le sel.","Monter le four à 210 °C. Retirer l’aluminium, badigeonner les travers du reste de sauce, enfourner avec les pommes de terre sur une autre plaque pour 30 min, en arrosant les travers 2 fois.","Salade : émincer finement le chou rouge, ajouter la pomme en bâtonnets, le vinaigre, 1 cs d’huile et une pincée de sel. Laisser mariner pendant la cuisson.","Servir les travers bien laqués avec les potatoes et la salade de chou."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-travers', 1200::numeric, null, null),
  (1, 'sauce-soja', 4::numeric, 'cs', null),
  (2, 'miel', 3::numeric, 'cs', null),
  (3, 'concentre-tomate', 2::numeric, 'cs', null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'paprika-fume', 2::numeric, 'cc', null),
  (6, 'cinq-epices', 1::numeric, 'cc', null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'pomme-de-terre', 900::numeric, null, null),
  (9, 'chou-rouge', 0.5::numeric, null, null),
  (10, 'pomme', 1::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'travers-de-porc-laques-et-potatoes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cotes-de-porc-flageolets-a-la-tomate-et-au-thym', 'recette', 'Côtes de porc, flageolets à la tomate et au thym', 'viande', 'poelee', 'haricots', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Sortir les côtes 15 min avant. Entailler le gras tous les 2 cm pour qu’elles ne se recroquevillent pas.","Faire revenir l’oignon et l’ail hachés dans 1 cs d’huile 4 min. Ajouter les tomates, le thym et le romarin, cuire 10 min.","Ajouter les flageolets rincés et les haricots verts, cuire 10 min à couvert. Saler et poivrer.","Saler les côtes, les cuire 4 à 5 min de chaque côté dans le reste d’huile à feu moyen-vif. Les laisser reposer 3 min.","Servir les côtes sur les flageolets, parsemées de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-cote', 800::numeric, null, null),
  (1, 'flageolets', 2::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'thym', 1::numeric, 'cc', null),
  (6, 'romarin', 0.5::numeric, 'cc', null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'haricots-verts', 300::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cotes-de-porc-flageolets-a-la-tomate-et-au-thym' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('rougail-saucisse', 'recette', 'Rougail saucisse', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, null, array[]::text[], '["Piquer les saucisses et les plonger 5 min dans l’eau bouillante pour retirer l’excès de gras. Les couper en rondelles épaisses.","Les faire dorer 8 min dans l’huile dans une cocotte.","Ajouter les oignons émincés, cuire 5 min. Ajouter l’ail, le gingembre râpé, le curcuma et le piment, remuer 1 min.","Ajouter les tomates en dés et le thym. Couvrir et laisser mijoter 25 min, en remuant de temps en temps : la sauce doit être épaisse.","Réchauffer les haricots rouges rincés 10 min avec un fond d’eau et une pincée de sel (le « grain » réunionnais).","Cuire le riz. Servir avec les haricots et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-toulouse', 600::numeric, null, null),
  (1, 'tomate', 600::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 20::numeric, null, null),
  (5, 'curcuma', 1::numeric, 'cc', null),
  (6, 'thym', 1::numeric, 'cc', null),
  (7, 'piment', 0.5::numeric, 'cc', null),
  (8, 'haricots-rouges', 1::numeric, null, null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'persil', 0.5::numeric, null, null),
  (11, 'huile-neutre', 1::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'rougail-saucisse' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('porc-effiloche-wraps-et-salade-de-chou-rouge', 'recette', 'Porc effiloché, wraps et salade de chou rouge', 'viande', 'wrap', 'tortillas', array['automne', 'hiver']::text[], 4, 20, 180, true, true, null, array['four']::text[], '["Frotter l’échine avec le paprika, le cumin, 1 cs de cassonade et le sel.","La saisir 8 min dans une cocotte sur toutes les faces. Ajouter les oignons en quartiers, l’ail, le concentré, le vinaigre, le reste de cassonade, le bouillon et 30 cl d’eau.","Couvrir et cuire 3 h au four à 150 °C (ou à feu très doux), en retournant la viande à mi-cuisson.","Effilocher la viande avec deux fourchettes et la mélanger avec la sauce réduite (faire réduire 10 min à découvert si besoin).","Salade : émincer finement le chou rouge, râper les carottes, mélanger avec la spécialité au soja, le jus du citron vert et une pincée de sel.","Garnir les tortillas chaudes de porc et de salade."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-echine', 1000::numeric, null, null),
  (1, 'paprika-fume', 2::numeric, 'cc', null),
  (2, 'cumin', 1::numeric, 'cc', null),
  (3, 'cassonade', 2::numeric, 'cs', null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'oignon', 2::numeric, null, null),
  (6, 'concentre-tomate', 3::numeric, 'cs', null),
  (7, 'vinaigre', 3::numeric, 'cs', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'tortilla', 8::numeric, null, null),
  (10, 'chou-rouge', 0.5::numeric, null, null),
  (11, 'carotte', 200::numeric, null, null),
  (12, 'soja-nature', 100::numeric, null, null),
  (13, 'citron-vert', 1::numeric, null, null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'porc-effiloche-wraps-et-salade-de-chou-rouge' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('ramen-au-porc-et-oeuf-mollet', 'recette', 'Ramen au porc et œuf mollet', 'viande', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 25, 30, true, true, null, array[]::text[], '["Œufs mollets : les plonger 6 min 30 dans l’eau bouillante, puis dans l’eau glacée. Les écaler et les faire mariner dans 2 cs de sauce soja et 4 cs d’eau.","Bouillon : faire revenir l’ail et le gingembre râpés 1 min dans l’huile de sésame. Ajouter 1,8 L d’eau, les cubes de bouillon et les champignons émincés, frémir 15 min.","Hors du feu, délayer le miso dans une louche de bouillon et le reverser. Ajouter le reste de sauce soja. Goûter.","Saisir le porc 4 min à feu vif dans une poêle, avec 1 cs de la marinade des œufs.","Cuire les nouilles selon le paquet. Couper les pak choïs en quatre et les cuire 3 min dans le bouillon.","Répartir les nouilles dans les bols, verser le bouillon, ajouter le porc, les pak choïs, le maïs, l’œuf coupé en deux, l’oignon nouveau et le sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-emince', 400::numeric, null, null),
  (1, 'nouilles', 250::numeric, null, null),
  (2, 'oeuf', 4::numeric, null, null),
  (3, 'miso', 2::numeric, 'cs', null),
  (4, 'sauce-soja', 4::numeric, 'cs', null),
  (5, 'bouillon', 2::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 20::numeric, null, null),
  (8, 'pak-choi', 2::numeric, null, null),
  (9, 'champignon', 200::numeric, null, null),
  (10, 'mais', 1::numeric, null, null),
  (11, 'oignon-nouveau', 3::numeric, null, null),
  (12, 'huile-sesame', 1::numeric, 'cs', null),
  (13, 'graines-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'ramen-au-porc-et-oeuf-mollet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('nouilles-sautees-au-porc-et-pak-choi', 'recette', 'Nouilles sautées au porc et pak choï', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Cuire les nouilles 1 min de moins que sur le paquet, les rincer à l’eau froide et les mélanger avec l’huile de sésame.","Sauce : mélanger la sauce hoisin, la sauce soja, le vinaigre et 3 cs d’eau.","Couper le pak choï en séparant les tiges (en tronçons) et les feuilles. Tailler la carotte en julienne.","Saisir le porc 4 min dans le wok très chaud avec l’huile neutre. Réserver.","Faire sauter l’ail, le gingembre, la carotte et les tiges de pak choï 3 min. Ajouter les feuilles 1 min.","Ajouter les nouilles, le porc et la sauce, mélanger 2 min à feu vif. Servir avec l’oignon nouveau et le sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-emince', 450::numeric, null, null),
  (1, 'nouilles', 250::numeric, null, null),
  (2, 'pak-choi', 3::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'oignon-nouveau', 3::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'sauce-hoisin', 3::numeric, 'cs', null),
  (8, 'sauce-soja', 3::numeric, 'cs', null),
  (9, 'vinaigre-riz', 1::numeric, 'cs', null),
  (10, 'huile-sesame', 1::numeric, 'cs', null),
  (11, 'huile-neutre', 2::numeric, 'cs', null),
  (12, 'graines-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'nouilles-sautees-au-porc-et-pak-choi' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('bol-de-porc-caramelise-facon-banh-mi', 'recette', 'Bol de porc caramélisé façon bánh mì', 'viande', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, true, false, null, array[]::text[], '["Pickles express : mélanger le vinaigre de riz, le sucre, le sel et 6 cs d’eau. Y plonger les carottes en julienne et les radis en rondelles. Laisser au moins 20 min.","Mariner le porc avec la sauce poisson, 1 cs de cassonade, l’ail haché et la citronnelle hachée très finement.","Cuire le riz.","Saisir le porc 4 min à feu vif dans l’huile. Ajouter le reste de cassonade et cuire 2 min pour caraméliser.","Couper le concombre en bâtonnets.","Composer les bols : riz, porc, pickles égouttés, concombre, coriandre et un peu de piment."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-emince', 500::numeric, null, null),
  (1, 'sauce-poisson', 2::numeric, 'cs', null),
  (2, 'cassonade', 2::numeric, 'cs', null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'citronnelle', 1::numeric, null, null),
  (5, 'carotte', 250::numeric, null, null),
  (6, 'radis', 1::numeric, null, null),
  (7, 'concombre', 1::numeric, null, null),
  (8, 'vinaigre-riz', 6::numeric, 'cs', null),
  (9, 'sucre', 1::numeric, 'cs', null),
  (10, 'coriandre', 1::numeric, null, null),
  (11, 'piment', 1::numeric, 'pincee', null),
  (12, 'riz', 300::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-porc-caramelise-facon-banh-mi' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('choucroute-garnie-legere', 'recette', 'Choucroute garnie légère', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 15, 50, true, true, null, array[]::text[], '["Rincer la choucroute à l’eau froide et bien l’égoutter (elle sera moins acide).","Faire revenir l’oignon émincé dans l’huile 4 min dans une grande cocotte.","Ajouter la moitié de la choucroute, l’échine coupée en 4 tranches, le reste de choucroute, le vin, 20 cl d’eau, le laurier et le poivre. Couvrir et cuire 30 min à feu doux.","Piquer la saucisse de Morteau et l’ajouter avec les pommes de terre épluchées entières. Cuire encore 25 min.","Couper la saucisse en rondelles et servir avec la moutarde."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'choucroute', 800::numeric, null, null),
  (1, 'saucisse-morteau', 350::numeric, null, null),
  (2, 'porc-echine', 400::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'pomme-de-terre', 800::numeric, null, null),
  (5, 'vin-blanc', 250::numeric, null, null),
  (6, 'laurier', 2::numeric, null, null),
  (7, 'poivre', 0.5::numeric, 'cc', null),
  (8, 'moutarde', 2::numeric, 'cs', null),
  (9, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'choucroute-garnie-legere' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('spaghetti-carbonara-sans-creme', 'recette', 'Spaghetti carbonara sans crème', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, true, true, null, array[]::text[], '["Cuire les spaghetti dans une grande casserole d’eau salée. Garder un grand verre d’eau de cuisson.","Pendant ce temps, faire dorer les lardons à sec 6 min dans une grande poêle avec la gousse d’ail écrasée (la retirer ensuite).","Battre 2 œufs entiers et 2 jaunes avec le parmesan et beaucoup de poivre (garder les 2 blancs pour une omelette).","Égoutter les pâtes, les verser dans la poêle des lardons hors du feu et mélanger.","Ajouter le mélange œufs-parmesan et 4 cs d’eau de cuisson en remuant vivement : la sauce doit devenir crémeuse sans faire d’œufs brouillés. Ajouter de l’eau si elle épaissit trop.","Servir aussitôt avec la salade assaisonnée de vinaigre et d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'spaghetti', 350::numeric, null, null),
  (1, 'lardons', 200::numeric, null, null),
  (2, 'oeuf', 4::numeric, null, null),
  (3, 'parmesan', 60::numeric, null, null),
  (4, 'poivre', 1::numeric, 'cc', null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'salade', 1::numeric, null, null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', null::numeric, 'qs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'spaghetti-carbonara-sans-creme' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('galettes-completes-jambon-oeuf-et-fromage', 'recette', 'Galettes complètes jambon, œuf et fromage', 'viande', 'galettes', 'sarrasin', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, true, true, null, array['four']::text[], '["Faire revenir les champignons émincés 6 min dans 1 cs d’huile, saler.","Faire chauffer une grande poêle à feu moyen avec un filet d’huile. Poser une galette, parsemer d’emmental au centre.","Casser un œuf au milieu, étaler le blanc avec le dos d’une cuillère sans crever le jaune. Ajouter une tranche de jambon et des champignons.","Cuire 3 à 4 min jusqu’à ce que le blanc soit pris, puis replier les bords en carré.","Recommencer pour les autres galettes en gardant les premières au four à 100 °C.","Servir avec la salade assaisonnée de moutarde, vinaigre et huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'galette-sarrasin', 6::numeric, null, null),
  (1, 'jambon-blanc', 240::numeric, null, null),
  (2, 'oeuf', 6::numeric, null, null),
  (3, 'emmental', 150::numeric, null, null),
  (4, 'champignon', 250::numeric, null, null),
  (5, 'salade', 1::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cc', null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'galettes-completes-jambon-oeuf-et-fromage' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-poireaux-au-jambon-et-pommes-de-terre', 'recette', 'Gratin de poireaux au jambon et pommes de terre', 'viande', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 35, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre en rondelles 12 min à l’eau salée. Couper les poireaux en tronçons de 10 cm et les cuire 12 min à la vapeur ou à l’eau.","Préchauffer le four à 200 °C.","Béchamel : chauffer 3 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait petit à petit en fouettant. Cuire 5 min jusqu’à épaississement. Ajouter la moutarde, la muscade, le sel, le poivre et la moitié de l’emmental.","Rouler chaque tronçon de poireau bien égoutté dans une demi-tranche de jambon.","Huiler le plat, étaler les pommes de terre, poser les roulés et napper de béchamel. Parsemer du reste d’emmental.","Gratiner 20 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poireau', 4::numeric, null, null),
  (1, 'jambon-blanc', 240::numeric, null, null),
  (2, 'pomme-de-terre', 700::numeric, null, null),
  (3, 'lait-sans-lactose', 500::numeric, null, null),
  (4, 'farine', 40::numeric, null, null),
  (5, 'huile-olive', 4::numeric, 'cs', null),
  (6, 'emmental', 100::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-poireaux-au-jambon-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tarte-flambee-aux-oignons-et-lardons', 'recette', 'Tarte flambée aux oignons et lardons', 'viande', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C (ou au maximum) avec la plaque à l’intérieur.","Émincer les oignons très finement.","Mélanger la crème de riz et la spécialité au soja avec la muscade, le sel et le poivre.","Dérouler les pâtes sur du papier cuisson et les étaler plus finement au rouleau. Étaler la crème jusqu’au bord, répartir les oignons et les lardons.","Faire glisser sur la plaque chaude et cuire 12 à 15 min, jusqu’à ce que les bords soient bien dorés.","Servir avec la salade assaisonnée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-pizza', 2::numeric, null, null),
  (1, 'creme-riz', 200::numeric, null, null),
  (2, 'soja-nature', 100::numeric, null, null),
  (3, 'oignon', 3::numeric, null, null),
  (4, 'lardons', 200::numeric, null, null),
  (5, 'muscade', 1::numeric, 'pincee', null),
  (6, 'salade', 1::numeric, null, null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tarte-flambee-aux-oignons-et-lardons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pizza-jambon-champignons-et-mozzarella', 'recette', 'Pizza jambon, champignons et mozzarella', 'viande', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque à l’intérieur.","Mélanger le coulis avec l’origan, 1 cs d’huile et le sel.","Émincer les champignons et les faire sauter 3 min à feu vif pour qu’ils ne rendent pas d’eau sur la pizza.","Étaler les pâtes, les napper de sauce en laissant 1 cm de bord. Répartir le jambon, les champignons, la mozzarella égouttée et déchirée, et les olives.","Cuire 12 à 15 min sur la plaque chaude.","À la sortie du four, ajouter la roquette et un filet d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-pizza', 2::numeric, null, null),
  (1, 'coulis-tomate', 250::numeric, null, null),
  (2, 'origan', 1::numeric, 'cc', null),
  (3, 'jambon-blanc', 160::numeric, null, null),
  (4, 'champignon', 250::numeric, null, null),
  (5, 'mozzarella', 250::numeric, null, null),
  (6, 'olives-noires', 50::numeric, null, null),
  (7, 'roquette', 60::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pizza-jambon-champignons-et-mozzarella' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('merguez-legumes-rotis-a-la-harissa-et-semoule', 'recette', 'Merguez, légumes rôtis à la harissa et semoule', 'viande', 'roti-four', 'semoule', array['ete']::text[], 4, 20, 35, true, true, null, array['four']::text[], '["Préchauffer le four à 210 °C.","Couper courgettes et aubergine en gros dés, les oignons en quartiers. Mélanger avec la harissa, le cumin, 3 cs d’huile et le sel.","Étaler sur une grande plaque avec les pois chiches égouttés, enfourner 20 min.","Ajouter les tomates cerises et les merguez, remettre 15 min en retournant les merguez à mi-cuisson.","Semoule : la couvrir du même volume d’eau bouillante salée avec 1 cs d’huile, attendre 5 min et égrainer. Ajouter le jus du citron et la menthe ciselée.","Servir la semoule avec les légumes rôtis et les merguez."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'merguez', 400::numeric, null, null),
  (1, 'courgette', 400::numeric, null, null),
  (2, 'aubergine', 300::numeric, null, null),
  (3, 'oignon-rouge', 2::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'pois-chiches', 1::numeric, null, null),
  (6, 'harissa', 1::numeric, 'cs', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'semoule', 250::numeric, null, null),
  (9, 'menthe', 0.5::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'huile-olive', 4::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'merguez-legumes-rotis-a-la-harissa-et-semoule' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('soupe-de-pois-casses-au-lard-fume', 'recette', 'Soupe de pois cassés au lard fumé', 'viande', 'soupe', 'légumineuses', array['automne', 'hiver']::text[], 4, 15, 60, true, true, null, array['mixeur']::text[], '["Rincer les pois cassés.","Faire dorer les lardons à sec dans une grande casserole. En garder un tiers pour la fin.","Ajouter l’huile, l’oignon, le poireau et les carottes émincés, cuire 5 min.","Ajouter les pois cassés, l’ail, le laurier, le thym, le bouillon et 1,5 L d’eau. Cuire 50 min à feu doux, en remuant de temps en temps (ça accroche).","Retirer le laurier, mixer, poivrer et saler si besoin (les lardons salent déjà).","Servir avec les lardons réservés et des tranches de pain grillé."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-casses', 300::numeric, null, null),
  (1, 'lardons', 150::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'poireau', 1::numeric, null, null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'laurier', 1::numeric, null, null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'pain-campagne', 200::numeric, null, null),
  (10, 'huile-olive', 1::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-de-pois-casses-au-lard-fume' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tajine-d-agneau-aux-pruneaux-et-amandes', 'recette', 'Tajine d’agneau aux pruneaux et amandes', 'viande', 'tajine', 'semoule', array['automne', 'hiver']::text[], 4, 20, 105, true, true, null, array[]::text[], '["Faire dorer l’agneau en morceaux dans 2 cs d’huile dans une cocotte, en deux fois. Réserver.","Faire fondre les oignons émincés 8 min. Ajouter l’ail et les épices, remuer 1 min.","Remettre la viande, ajouter le bouillon et 50 cl d’eau. Couvrir et mijoter 1 h 15 à feu doux.","Ajouter les pruneaux et le miel, cuire encore 25 min à découvert : la sauce doit être sirupeuse et la viande fondante.","Faire griller les amandes et le sésame 3 min à sec.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile.","Servir parsemé d’amandes, de sésame et de coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-epaule', 900::numeric, null, null),
  (1, 'pruneaux', 150::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'ras-el-hanout', 2::numeric, 'cc', null),
  (5, 'cannelle', 1::numeric, 'cc', null),
  (6, 'gingembre-moulu', 1::numeric, 'cc', null),
  (7, 'miel', 2::numeric, 'cs', null),
  (8, 'amandes', 40::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'semoule', 250::numeric, null, null),
  (12, 'graines-sesame', 1::numeric, 'cs', null),
  (13, 'huile-olive', 3::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tajine-d-agneau-aux-pruneaux-et-amandes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-d-agneau-aux-epinards', 'recette', 'Curry d’agneau aux épinards', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 75, true, true, null, array['mixeur']::text[], '["Faire dorer l’agneau en morceaux dans 2 cs d’huile, en deux fois. Réserver.","Faire revenir les oignons hachés 8 min, ajouter l’ail, le gingembre et les épices, remuer 1 min.","Ajouter les tomates, la viande et 30 cl d’eau. Couvrir et mijoter 1 h.","Faire décongeler les épinards à la poêle, les presser et les mixer grossièrement.","Ajouter les épinards au curry, cuire 10 min à découvert. Hors du feu, ajouter la spécialité au soja.","Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-epaule', 800::numeric, null, null),
  (1, 'epinards-surgeles', 500::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 20::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'garam-masala', 2::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'coriandre-moulue', 1::numeric, 'cc', null),
  (9, 'curcuma', 1::numeric, 'cc', null),
  (10, 'soja-nature', 150::numeric, null, null),
  (11, 'riz', 300::numeric, null, null),
  (12, 'huile-neutre', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-d-agneau-aux-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tomates-farcies-et-riz', 'recette', 'Tomates farcies et riz', 'viande', 'farci', 'riz', array['ete']::text[], 4, 30, 45, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Choisir 8 belles tomates, couper un chapeau, les évider avec une cuillère et réserver la pulpe. Saler l’intérieur et les retourner 10 min sur une grille.","Farce : mélanger la chair à saucisse, l’oignon et l’ail hachés, le persil, la chapelure, l’œuf, les herbes et le poivre.","Remplir les tomates, remettre les chapeaux et les ranger dans un plat huilé.","Mélanger le riz cru avec la pulpe hachée, 30 cl d’eau et une pincée de sel, le verser autour des tomates : il cuit dans le jus.","Arroser d’huile et enfourner 45 min. Vérifier à mi-cuisson que le riz a encore assez de liquide, sinon ajouter un peu d’eau."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tomate', 1400::numeric, null, null),
  (1, 'chair-saucisse', 400::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'persil', 1::numeric, null, null),
  (5, 'chapelure', 30::numeric, null, null),
  (6, 'oeuf', 1::numeric, null, null),
  (7, 'herbes-provence', 1::numeric, 'cc', null),
  (8, 'riz', 250::numeric, null, null),
  (9, 'huile-olive', 2::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tomates-farcies-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('courgettes-farcies-au-boeuf-et-boulgour', 'recette', 'Courgettes farcies au bœuf et boulgour', 'viande', 'farci', 'boulgour', array['ete']::text[], 4, 25, 35, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Couper 4 courgettes en deux dans la longueur, les creuser en laissant 1 cm de chair. Hacher la chair retirée.","Cuire le boulgour 10 min dans 2 fois son volume d’eau salée, égoutter.","Faire revenir l’oignon et l’ail hachés dans 1 cs d’huile 3 min, ajouter le bœuf et la chair de courgette, cuire 8 min. Ajouter le cumin, le boulgour, la menthe ciselée, sel et poivre.","Verser le coulis au fond du plat. Remplir les courgettes de farce, les poser sur la sauce.","Parsemer de feta, arroser du reste d’huile et cuire 35 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'courgette', 1200::numeric, null, null),
  (1, 'boeuf-hache', 400::numeric, null, null),
  (2, 'boulgour', 120::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'coulis-tomate', 400::numeric, null, null),
  (6, 'feta', 100::numeric, null, null),
  (7, 'menthe', 0.5::numeric, null, null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'courgettes-farcies-au-boeuf-et-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tom-kha-kai-soupe-de-poulet-coco-citronnelle', 'recette', 'Tom kha kai (soupe de poulet coco-citronnelle)', 'viande', 'soupe', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Couper la citronnelle en tronçons de 3 cm et l’écraser, trancher le gingembre.","Porter à frémissement 80 cl d’eau avec le bouillon, la citronnelle et le gingembre, cuire 10 min pour infuser.","Ajouter le lait de coco, le poulet en fines lamelles et les champignons émincés. Cuire 8 min sans faire bouillir fort.","Ajouter les tomates cerises coupées en deux, la sauce poisson, la cassonade et le jus des citrons verts. Goûter : salé, acide et doux à la fois.","Cuire le riz.","Servir la soupe avec un bol de riz et beaucoup de coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 500::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'citronnelle', 2::numeric, null, null),
  (3, 'gingembre', 30::numeric, null, null),
  (4, 'champignon', 250::numeric, null, null),
  (5, 'tomate-cerise', 200::numeric, null, null),
  (6, 'sauce-poisson', 3::numeric, 'cs', null),
  (7, 'citron-vert', 2::numeric, null, null),
  (8, 'cassonade', 1::numeric, 'cc', null),
  (9, 'coriandre', 1::numeric, null, null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'riz', 250::numeric, null, null),
  (12, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tom-kha-kai-soupe-de-poulet-coco-citronnelle' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-de-boeuf-thaie-et-nouilles-de-riz', 'recette', 'Salade de bœuf thaïe et nouilles de riz', 'viande', 'salade', 'nouilles', array['ete']::text[], 4, 25, 10, true, false, null, array[]::text[], '["Sauce : mélanger le jus des citrons verts, la sauce poisson, la cassonade, l’ail râpé et le piment.","Cuire les nouilles de riz selon le paquet, les rincer à l’eau froide et les égoutter.","Saisir le bœuf 2 à 3 min de chaque côté dans l’huile à feu très vif, le laisser reposer 5 min puis le trancher finement.","Couper le concombre en demi-rondelles, les tomates en deux, l’oignon en fines lamelles.","Mélanger les nouilles, les légumes, les herbes, le bœuf et la sauce.","Parsemer de cacahuètes concassées."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-steak', 500::numeric, null, null),
  (1, 'nouilles-riz', 200::numeric, null, null),
  (2, 'concombre', 1::numeric, null, null),
  (3, 'tomate-cerise', 250::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'menthe', 1::numeric, null, null),
  (6, 'coriandre', 1::numeric, null, null),
  (7, 'cacahuetes', 50::numeric, null, null),
  (8, 'sauce-poisson', 4::numeric, 'cs', null),
  (9, 'citron-vert', 3::numeric, null, null),
  (10, 'cassonade', 1::numeric, 'cs', null),
  (11, 'ail', 1::numeric, null, null),
  (12, 'piment', 1::numeric, 'pincee', null),
  (13, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-boeuf-thaie-et-nouilles-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('brochettes-de-porc-au-paprika-fume-et-pommes-de-terre-grillees', 'recette', 'Brochettes de porc au paprika fumé et pommes de terre grillées', 'viande', 'brochettes', 'pommes de terre', array['printemps', 'ete']::text[], 4, 25, 30, true, true, null, array[]::text[], '["Couper le porc en cubes, le mariner 20 min avec le paprika fumé, l’ail râpé, le jus du citron, l’origan, 2 cs d’huile et ½ cc de sel.","Cuire les pommes de terre entières 15 min à l’eau salée, les couper en deux et les faire griller 10 min face coupée dans 2 cs d’huile.","Monter les brochettes en alternant porc, oignon rouge et rondelles de courgette.","Les cuire 12 min à la poêle-gril (ou au barbecue) avec le reste d’huile, en les tournant.","Sauce : mélanger la spécialité au soja avec la ciboulette ciselée, une pincée de sel et de poivre.","Servir les brochettes avec les pommes de terre et la sauce."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-filet-mignon', 600::numeric, null, null),
  (1, 'paprika-fume', 2::numeric, 'cc', null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'origan', 1::numeric, 'cc', null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'courgette', 300::numeric, null, null),
  (7, 'pomme-de-terre', 800::numeric, null, null),
  (8, 'soja-nature', 150::numeric, null, null),
  (9, 'ciboulette', 0.5::numeric, null, null),
  (10, 'huile-olive', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'brochettes-de-porc-au-paprika-fume-et-pommes-de-terre-grillees' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saltimbocca-de-dinde-au-jambon-cru-gnocchis-poeles', 'recette', 'Saltimbocca de dinde au jambon cru, gnocchis poêlés', 'viande', 'poelee', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Aplatir les escalopes, les couper en deux. Poser sur chacune une tranche de jambon cru et un peu de romarin, fixer avec un cure-dent. Fariner légèrement côté viande.","Faire dorer les gnocchis 6 à 8 min dans 2 cs d’huile à feu moyen-vif, sans les cuire avant. Ajouter les épinards et l’ail haché pour la dernière minute.","Cuire les saltimbocca 2 min côté jambon, puis 2 min côté dinde dans le reste d’huile.","Les retirer, verser le vin blanc dans la poêle et faire réduire 2 min en grattant les sucs. Ajouter le jus de citron.","Servir la dinde nappée de jus avec les gnocchis aux épinards."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 500::numeric, null, null),
  (1, 'jambon-cru', 120::numeric, null, null),
  (2, 'romarin', 1::numeric, 'cc', null),
  (3, 'vin-blanc', 100::numeric, null, null),
  (4, 'gnocchi', 500::numeric, null, null),
  (5, 'epinards-frais', 200::numeric, null, null),
  (6, 'ail', 1::numeric, null, null),
  (7, 'citron', 0.5::numeric, null, null),
  (8, 'farine', 1::numeric, 'cs', null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saltimbocca-de-dinde-au-jambon-cru-gnocchis-poeles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-au-vinaigre-et-a-la-tomate-riz', 'recette', 'Poulet au vinaigre et à la tomate, riz', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, true, true, null, array[]::text[], '["Saler et poivrer le poulet. Le dorer 8 min côté peau puis 3 min de l’autre dans l’huile, dans une cocotte.","Retirer l’excès de gras. Ajouter les échalotes émincées et l’ail en chemise, cuire 3 min.","Verser le vinaigre et laisser réduire de moitié à feu vif (2 à 3 min) : l’acidité s’adoucit.","Ajouter le vin blanc, les tomates, le concentré et le thym. Couvrir et mijoter 30 min.","Cuire le riz.","Retirer le poulet, faire réduire la sauce 5 min si besoin. Servir avec le riz et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-haut-cuisse', 1000::numeric, null, null),
  (1, 'vinaigre', 100::numeric, null, null),
  (2, 'echalote', 3::numeric, null, null),
  (3, 'ail', 4::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'concentre-tomate', 20::numeric, null, null),
  (6, 'vin-blanc', 150::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-vinaigre-et-a-la-tomate-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('orge-perle-facon-pilaf-poulet-et-poireaux', 'recette', 'Orge perlé façon pilaf, poulet et poireaux', 'viande', 'riz-plat', 'orge', array['automne', 'hiver']::text[], 4, 15, 40, true, true, null, array[]::text[], '["Couper le poulet en dés, le dorer 5 min dans 1 cs d’huile dans une cocotte. Réserver.","Faire revenir les poireaux émincés, la carotte en dés et les champignons 6 min dans le reste d’huile.","Ajouter l’orge rincé, remuer 2 min pour l’enrober, puis verser le vin blanc.","Ajouter 1 L d’eau chaude avec les cubes de bouillon et le thym. Couvrir et cuire 30 min à feu doux, en remuant de temps en temps, jusqu’à ce que l’orge soit tendre.","Remettre le poulet 5 min. Ajouter le parmesan et le persil, poivrer."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 500::numeric, null, null),
  (1, 'orge', 280::numeric, null, null),
  (2, 'poireau', 2::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'champignon', 200::numeric, null, null),
  (5, 'bouillon', 2::numeric, null, null),
  (6, 'vin-blanc', 100::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'parmesan', 40::numeric, null, null),
  (9, 'persil', 0.5::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'orge-perle-facon-pilaf-poulet-et-poireaux' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('petit-epeautre-mijote-aux-saucisses-et-legumes', 'recette', 'Petit épeautre mijoté aux saucisses et légumes', 'viande', 'mijote', 'épeautre', array['automne', 'hiver']::text[], 4, 15, 50, true, true, null, array[]::text[], '["Faire tremper le petit épeautre 1 h si possible (sinon prévoir 10 min de cuisson en plus).","Dorer les saucisses coupées en tronçons dans l’huile, dans une cocotte, 6 min. Réserver.","Faire revenir l’oignon, les carottes en rondelles et le céleri émincé 5 min.","Ajouter l’épeautre égoutté, l’ail, le laurier, le thym, le bouillon et 90 cl d’eau. Couvrir et cuire 25 min.","Ajouter le chou émincé et les saucisses, cuire encore 20 min. Poivrer."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saucisse-toulouse', 500::numeric, null, null),
  (1, 'epeautre', 250::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'celeri', 2::numeric, null, null),
  (5, 'chou-vert', 0.5::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'bouillon', 2::numeric, null, null),
  (8, 'laurier', 1::numeric, null, null),
  (9, 'thym', 1::numeric, 'cc', null),
  (10, 'huile-olive', 1::numeric, 'cs', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'petit-epeautre-mijote-aux-saucisses-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poulet-satay-sauce-cacahuete-nouilles-et-concombre', 'recette', 'Poulet satay sauce cacahuète, nouilles et concombre', 'viande', 'brochettes', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, true, true, null, array[]::text[], '["Couper le poulet en lanières. Les mélanger avec 1 cs de sauce soja, le curry, le curcuma et 1 cs d’huile. Les enfiler sur des piques en accordéon.","Sauce : chauffer doucement le beurre de cacahuète, le lait de coco, le reste de sauce soja, la cassonade, l’ail râpé et le jus d’1 citron vert en remuant jusqu’à ce que ce soit lisse.","Cuire les nouilles selon le paquet, les rincer à l’eau froide.","Cuire les brochettes 8 à 10 min dans une poêle-gril avec le reste d’huile.","Couper le concombre et la carotte en bâtonnets.","Servir les brochettes sur les nouilles avec les crudités, la sauce, les cacahuètes et la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 600::numeric, null, null),
  (1, 'beurre-cacahuete', 80::numeric, null, null),
  (2, 'lait-coco', 200::numeric, null, null),
  (3, 'sauce-soja', 3::numeric, 'cs', null),
  (4, 'curry', 1::numeric, 'cc', null),
  (5, 'curcuma', 0.5::numeric, 'cc', null),
  (6, 'citron-vert', 2::numeric, null, null),
  (7, 'cassonade', 1::numeric, 'cs', null),
  (8, 'ail', 1::numeric, null, null),
  (9, 'nouilles-riz', 250::numeric, null, null),
  (10, 'concombre', 1::numeric, null, null),
  (11, 'carotte', 200::numeric, null, null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'cacahuetes', 30::numeric, null, null),
  (14, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-satay-sauce-cacahuete-nouilles-et-concombre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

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
values ('moules-a-la-tomate-et-au-chorizo-pates', 'recette', 'Moules à la tomate et au chorizo, pâtes', 'poisson', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 20, 25, true, true, null, array[]::text[], '["Gratter et rincer les moules à l’eau froide. Jeter celles qui sont cassées ou qui restent ouvertes quand on tape dessus.","Dans une grande cocotte, faire suer les échalotes émincées dans l’huile 3 min. Ajouter le vin blanc et les moules, couvrir et cuire 5 à 6 min à feu vif en secouant : elles s’ouvrent.","Retirer les moules, filtrer le jus de cuisson. Décortiquer les trois quarts des moules (garder les autres pour la décoration).","Faire revenir le chorizo en petits dés et l’ail 2 min dans la cocotte, ajouter les tomates, le jus des moules filtré et le piment. Laisser réduire 10 min.","Cuire les pâtes. Les égoutter et les mélanger à la sauce avec les moules décortiquées.","Servir avec les moules entières et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'moules', 1500::numeric, null, null),
  (1, 'chorizo', 80::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'echalote', 2::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'vin-blanc', 150::numeric, null, null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'pates', 300::numeric, null, null),
  (8, 'piment', 1::numeric, 'pincee', null),
  (9, 'huile-olive', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'moules-a-la-tomate-et-au-chorizo-pates' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('mouclade-au-curry-et-riz', 'recette', 'Mouclade au curry et riz', 'poisson', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 20, true, true, null, array[]::text[], '["Nettoyer les moules. Cuire le riz.","Faire suer 1 échalote dans l’huile, ajouter le vin et les moules, couvrir et cuire 5 min à feu vif. Filtrer le jus.","Décortiquer la moitié des moules pour que ce soit plus facile à manger et à réchauffer.","Dans une casserole, faire suer les 2 autres échalotes et l’ail, ajouter le curry et le curcuma 30 s.","Verser 25 cl de jus de moules, la crème de riz et la Maïzena délayée dans un peu d’eau. Cuire 3 min jusqu’à ce que la sauce nappe.","Ajouter toutes les moules, réchauffer 1 min, poivrer et parsemer de persil. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'moules', 1600::numeric, null, null),
  (1, 'echalote', 3::numeric, null, null),
  (2, 'ail', 1::numeric, null, null),
  (3, 'vin-blanc', 150::numeric, null, null),
  (4, 'curry', 2::numeric, 'cc', null),
  (5, 'curcuma', 0.5::numeric, 'cc', null),
  (6, 'creme-riz', 200::numeric, null, null),
  (7, 'maizena', 1::numeric, 'cc', null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'riz', 280::numeric, null, null),
  (10, 'huile-olive', 1::numeric, 'cs', null),
  (11, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'mouclade-au-curry-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('encornets-a-la-tomate-riz-pilaf', 'recette', 'Encornets à la tomate, riz pilaf', 'poisson', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 45, true, true, null, array[]::text[], '["Faire décongeler les encornets dans une passoire, les éponger.","Faire revenir l’oignon et l’ail hachés 4 min dans 2 cs d’huile. Ajouter les encornets et cuire 3 min à feu vif.","Déglacer au vin blanc, ajouter les tomates, le paprika fumé, les herbes et le piment. Couvrir et mijoter 35 min à feu doux : les encornets doivent devenir tendres (une cuisson moyenne les rend caoutchouteux, une longue les attendrit).","Riz pilaf : faire revenir le riz 2 min dans le reste d’huile, verser 45 cl d’eau bouillante avec le bouillon, couvrir et cuire 12 min.","Ajouter les olives aux encornets 5 min avant la fin. Servir avec le riz et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'encornet', 600::numeric, null, null),
  (1, 'tomates-concassees', 1::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'vin-blanc', 100::numeric, null, null),
  (5, 'paprika-fume', 1::numeric, 'cc', null),
  (6, 'herbes-provence', 1::numeric, 'cc', null),
  (7, 'olives-noires', 50::numeric, null, null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'riz', 280::numeric, null, null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null),
  (13, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'encornets-a-la-tomate-riz-pilaf' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('encornets-sautes-a-l-ail-et-au-persil-orzo-au-citron', 'recette', 'Encornets sautés à l’ail et au persil, orzo au citron', 'poisson', 'poelee', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Cuire l’orzo 9 min dans l’eau bouillante salée, l’égoutter et le mélanger avec le zeste d’1 citron et 1 cs d’huile.","Faire sauter la courgette en dés et les tomates cerises 5 min dans 1 cs d’huile, saler et ajouter à l’orzo.","Bien éponger les encornets (sinon ils bouillent au lieu de dorer).","Chauffer 3 cs d’huile dans une grande poêle à feu très vif. Saisir les encornets 2 min sans les remuer, puis ajouter l’ail haché et le piment et cuire encore 1 min.","Hors du feu, ajouter le persil haché et le jus d’1 citron. Saler.","Servir sur l’orzo avec des quartiers du 2e citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'encornet', 600::numeric, null, null),
  (1, 'ail', 4::numeric, null, null),
  (2, 'persil', 1::numeric, null, null),
  (3, 'citron', 2::numeric, null, null),
  (4, 'orzo', 280::numeric, null, null),
  (5, 'tomate-cerise', 250::numeric, null, null),
  (6, 'courgette', 300::numeric, null, null),
  (7, 'piment', 1::numeric, 'pincee', null),
  (8, 'huile-olive', 5::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'encornets-sautes-a-l-ail-et-au-persil-orzo-au-citron' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('fideua-aux-crevettes-et-encornets', 'recette', 'Fideuà aux crevettes et encornets', 'poisson', 'riz-plat', 'pâtes', array['printemps', 'ete']::text[], 4, 20, 30, true, true, null, array[]::text[], '["Casser les spaghetti en morceaux de 3 cm. Les faire dorer 4 min dans 2 cs d’huile dans une grande poêle en remuant. Réserver.","Saisir les crevettes et les encornets 2 min à feu vif dans 1 cs d’huile, réserver.","Faire revenir l’oignon et l’ail hachés 4 min, ajouter les tomates râpées (ou en petits dés), le paprika et le curcuma, cuire 5 min.","Ajouter les pâtes, mélanger, verser 80 cl de bouillon chaud. Cuire 10 min à feu moyen sans remuer, jusqu’à absorption.","Répartir les fruits de mer et les petits pois sur le dessus, couvrir et cuire 4 min.","Servir avec le persil et des quartiers de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'spaghetti', 300::numeric, null, null),
  (1, 'crevettes-crues', 250::numeric, null, null),
  (2, 'encornet', 250::numeric, null, null),
  (3, 'tomate', 300::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 3::numeric, null, null),
  (6, 'paprika-fume', 1::numeric, 'cc', null),
  (7, 'curcuma', 0.5::numeric, 'cc', null),
  (8, 'bouillon', 2::numeric, null, null),
  (9, 'petits-pois', 150::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'persil', 0.5::numeric, null, null),
  (12, 'huile-olive', 4::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'fideua-aux-crevettes-et-encornets' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('spaghetti-aux-crevettes-courgettes-et-citron', 'recette', 'Spaghetti aux crevettes, courgettes et citron', 'poisson', 'pates', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 15, true, true, null, array[]::text[], '["Cuire les spaghetti dans l’eau bouillante salée. Garder un verre d’eau de cuisson.","Râper les courgettes en gros (ou les tailler en fines lamelles).","Saisir les crevettes 2 min de chaque côté dans 2 cs d’huile avec l’ail émincé et le piment. Réserver.","Dans la même poêle, faire sauter les courgettes et les tomates cerises coupées en deux 4 min avec le reste d’huile.","Ajouter les pâtes, les crevettes, le zeste et le jus du citron et un peu d’eau de cuisson. Mélanger 1 min.","Servir avec le basilic."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'spaghetti', 320::numeric, null, null),
  (1, 'crevettes-crues', 400::numeric, null, null),
  (2, 'courgette', 500::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'tomate-cerise', 200::numeric, null, null),
  (6, 'basilic', 0.5::numeric, null, null),
  (7, 'piment', 1::numeric, 'pincee', null),
  (8, 'huile-olive', 4::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'spaghetti-aux-crevettes-courgettes-et-citron' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-rouge-de-crevettes-a-l-ananas', 'recette', 'Curry rouge de crevettes à l’ananas', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Cuire le riz.","Faire revenir la pâte de curry 1 min dans l’huile, ajouter un tiers du lait de coco et cuire 2 min.","Ajouter le reste du lait de coco, 10 cl d’eau, la sauce poisson et les haricots verts. Cuire 8 min.","Ajouter l’ananas en morceaux et les tomates cerises, cuire 3 min.","Ajouter les crevettes et cuire 3 min seulement : elles deviennent roses.","Ajouter le jus du citron vert et le basilic. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 450::numeric, null, null),
  (1, 'pate-curry-rouge', 2::numeric, 'cs', null),
  (2, 'lait-coco', 400::numeric, null, null),
  (3, 'ananas', 0.5::numeric, null, null),
  (4, 'haricots-verts', 250::numeric, null, null),
  (5, 'tomate-cerise', 200::numeric, null, null),
  (6, 'sauce-poisson', 2::numeric, 'cs', null),
  (7, 'citron-vert', 1::numeric, null, null),
  (8, 'basilic', 0.5::numeric, null, null),
  (9, 'riz', 300::numeric, null, null),
  (10, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-rouge-de-crevettes-a-l-ananas' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('udon-sautes-aux-crevettes-et-legumes', 'recette', 'Udon sautés aux crevettes et légumes', 'poisson', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 10, true, true, null, array[]::text[], '["Plonger les udon 1 min dans l’eau bouillante pour les détacher, égoutter.","Émincer le chou chinois, la carotte en julienne et les champignons.","Saisir les crevettes 2 min dans le wok très chaud avec 1 cs d’huile, réserver.","Faire sauter l’ail, le gingembre, la carotte et les champignons 3 min, puis le chou 2 min.","Ajouter les udon, la sauce soja, la sauce hoisin et 3 cs d’eau. Mélanger 2 min.","Remettre les crevettes, ajouter l’huile de sésame, l’oignon nouveau et le sésame."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'udon', 600::numeric, null, null),
  (1, 'crevettes-crues', 400::numeric, null, null),
  (2, 'chou-chinois', 0.5::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'champignon', 200::numeric, null, null),
  (5, 'oignon-nouveau', 3::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 15::numeric, null, null),
  (8, 'sauce-soja', 4::numeric, 'cs', null),
  (9, 'sauce-hoisin', 1::numeric, 'cs', null),
  (10, 'huile-sesame', 1::numeric, 'cs', null),
  (11, 'huile-neutre', 2::numeric, 'cs', null),
  (12, 'graines-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'udon-sautes-aux-crevettes-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('brochettes-de-crevettes-salade-de-riz-a-la-mangue', 'recette', 'Brochettes de crevettes, salade de riz à la mangue', 'poisson', 'brochettes', 'riz', array['ete']::text[], 4, 25, 15, true, true, null, array[]::text[], '["Cuire le riz, l’étaler sur une plaque pour qu’il refroidisse vite.","Mariner les crevettes 15 min avec l’ail râpé, le zeste et le jus d’1 citron vert, le paprika et 2 cs d’huile.","Couper la mangue et le concombre en dés, l’oignon rouge en fines lamelles.","Vinaigrette : jus de 2 citrons verts, sauce poisson, 2 cs d’huile.","Mélanger le riz froid, la mangue, le concombre, l’oignon, la coriandre et la vinaigrette.","Enfiler les crevettes sur des piques et les cuire 2 min de chaque côté à la poêle-gril. Servir sur la salade avec les cacahuètes."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 500::numeric, null, null),
  (1, 'ail', 2::numeric, null, null),
  (2, 'citron-vert', 3::numeric, null, null),
  (3, 'paprika', 1::numeric, 'cc', null),
  (4, 'riz', 250::numeric, null, null),
  (5, 'mangue', 1::numeric, null, null),
  (6, 'concombre', 1::numeric, null, null),
  (7, 'oignon-rouge', 1::numeric, null, null),
  (8, 'coriandre', 1::numeric, null, null),
  (9, 'cacahuetes', 40::numeric, null, null),
  (10, 'sauce-poisson', 1::numeric, 'cs', null),
  (11, 'huile-olive', 4::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'brochettes-de-crevettes-salade-de-riz-a-la-mangue' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poke-bowl-au-saumon-snacke-mangue-et-edamame', 'recette', 'Poke bowl au saumon snacké, mangue et edamame', 'poisson', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, true, false, null, array[]::text[], '["Cuire le riz. Le mélanger encore chaud avec le vinaigre de riz, le sucre et le sel, puis le laisser tiédir.","Cuire les edamame 4 min à l’eau bouillante, les rafraîchir.","Couper le saumon en cubes de 2 cm. Les saisir 1 min de chaque côté dans une poêle très chaude, puis les arroser de 2 cs de sauce soja et les enrober de sésame.","Couper la mangue, l’avocat et le concombre en dés, râper la carotte.","Sauce : 2 cs de sauce soja, l’huile de sésame et 1 cs d’eau.","Composer les bols : riz, saumon, légumes et fruits en petits tas, sauce, oignon nouveau."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'riz', 280::numeric, null, null),
  (2, 'vinaigre-riz', 3::numeric, 'cs', null),
  (3, 'sucre', 1::numeric, 'cs', null),
  (4, 'edamame', 200::numeric, null, null),
  (5, 'mangue', 1::numeric, null, null),
  (6, 'avocat', 2::numeric, null, null),
  (7, 'concombre', 1::numeric, null, null),
  (8, 'carotte', 150::numeric, null, null),
  (9, 'sauce-soja', 4::numeric, 'cs', null),
  (10, 'huile-sesame', 1::numeric, 'cs', null),
  (11, 'graines-sesame', 2::numeric, 'cs', null),
  (12, 'oignon-nouveau', 2::numeric, null, null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poke-bowl-au-saumon-snacke-mangue-et-edamame' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saumon-a-l-unilaterale-poireaux-fondants-et-pommes-de-terre', 'recette', 'Saumon à l’unilatérale, poireaux fondants et pommes de terre', 'poisson', 'poelee', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Cuire les pommes de terre à la vapeur ou à l’eau salée 20 min.","Émincer les poireaux et les faire fondre 15 min à couvert dans 1 cs d’huile avec une pincée de sel et 3 cs d’eau.","Ajouter la crème de riz et la moutarde à l’ancienne aux poireaux, cuire 3 min.","Saler les pavés côté peau. Les cuire uniquement côté peau 8 à 10 min dans 2 cs d’huile à feu moyen : la chair cuit doucement par le dessous et le dessus reste nacré.","Servir le saumon sur les poireaux avec les pommes de terre, l’aneth et un filet de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 550::numeric, null, null),
  (1, 'poireau', 4::numeric, null, null),
  (2, 'pomme-de-terre', 800::numeric, null, null),
  (3, 'creme-riz', 150::numeric, null, null),
  (4, 'moutarde-ancienne', 1::numeric, 'cs', null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'aneth', 0.5::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-a-l-unilaterale-poireaux-fondants-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gratin-de-pates-au-saumon-et-brocoli', 'recette', 'Gratin de pâtes au saumon et brocoli', 'poisson', 'gratin', 'pâtes', array['automne', 'hiver']::text[], 4, 20, 25, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les pâtes 3 min de moins que sur le paquet, ajouter le brocoli en fleurettes pour les 3 dernières minutes. Égoutter.","Béchamel : chauffer l’huile, ajouter la farine, remuer 1 min, puis verser le lait en fouettant. Cuire 5 min. Ajouter la moutarde, la muscade, le sel, le poivre et l’aneth.","Couper le saumon cru en cubes.","Mélanger les pâtes, le brocoli, le saumon et la béchamel, verser dans le plat.","Parsemer d’emmental et cuire 20 à 25 min."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 300::numeric, null, null),
  (1, 'saumon', 400::numeric, null, null),
  (2, 'brocoli', 400::numeric, null, null),
  (3, 'lait-sans-lactose', 500::numeric, null, null),
  (4, 'farine', 40::numeric, null, null),
  (5, 'huile-olive', 3::numeric, 'cs', null),
  (6, 'emmental', 100::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cc', null),
  (8, 'muscade', 1::numeric, 'pincee', null),
  (9, 'aneth', 0.5::numeric, null, null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-pates-au-saumon-et-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('quiche-au-saumon-epinards-et-aneth', 'recette', 'Quiche au saumon, épinards et aneth', 'poisson', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 40, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte et la piquer.","Faire tomber les épinards 2 min à la poêle avec 1 cs d’huile, les presser.","Couper le saumon en dés.","Battre les œufs, le lait, la crème de riz, l’aneth, la muscade, le sel et le poivre.","Répartir les épinards et le saumon sur la pâte, verser l’appareil. Cuire 40 min.","Servir tiède avec la salade assaisonnée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-brisee', 1::numeric, null, null),
  (1, 'saumon', 300::numeric, null, null),
  (2, 'epinards-frais', 200::numeric, null, null),
  (3, 'oeuf', 3::numeric, null, null),
  (4, 'lait-sans-lactose', 200::numeric, null, null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'aneth', 0.5::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'salade', 1::numeric, null, null),
  (9, 'vinaigre', 1::numeric, 'cs', null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quiche-au-saumon-epinards-et-aneth' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-de-pates-au-saumon-fume-concombre-et-aneth', 'recette', 'Salade de pâtes au saumon fumé, concombre et aneth', 'poisson', 'salade', 'pâtes', array['ete']::text[], 4, 20, 10, true, false, null, array[]::text[], '["Cuire les pâtes, les rincer à l’eau froide. Cuire les petits pois 4 min avec les pâtes.","Cuire les œufs 9 min, les refroidir et les écaler.","Couper le concombre en dés, les radis en rondelles, le saumon en lanières.","Sauce : mélanger la spécialité au soja, le jus du citron, la moutarde, l’huile, l’aneth haché, sel et poivre.","Mélanger les pâtes, les légumes, le saumon et la sauce. Ajouter les œufs en quartiers."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates-completes', 280::numeric, null, null),
  (1, 'saumon-fume', 120::numeric, null, null),
  (2, 'oeuf', 4::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'radis', 1::numeric, null, null),
  (5, 'petits-pois', 200::numeric, null, null),
  (6, 'aneth', 1::numeric, null, null),
  (7, 'soja-nature', 150::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'moutarde', 1::numeric, 'cc', null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-pates-au-saumon-fume-concombre-et-aneth' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('truite-en-papillote-fenouil-et-orange-boulgour', 'recette', 'Truite en papillote, fenouil et orange, boulgour', 'poisson', 'papillote', 'boulgour', array['automne', 'hiver']::text[], 4, 20, 20, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C.","Émincer finement les fenouils, les faire revenir 8 min dans 2 cs d’huile avec une pincée de sel.","Découper 4 grandes feuilles de papier cuisson. Poser du fenouil au centre, un morceau de truite, 2 rondelles d’orange, des olives, du thym, sel, poivre et un filet d’huile.","Fermer les papillotes hermétiquement et cuire 15 min.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée, ajouter le jus de la 2e orange et le persil.","Ouvrir les papillotes à table et servir avec le boulgour."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'truite', 500::numeric, null, null),
  (1, 'fenouil', 2::numeric, null, null),
  (2, 'orange', 2::numeric, null, null),
  (3, 'olives-noires', 40::numeric, null, null),
  (4, 'thym', 1::numeric, 'cc', null),
  (5, 'boulgour', 250::numeric, null, null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'huile-olive', 4::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'truite-en-papillote-fenouil-et-orange-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('truite-aux-amandes-pommes-vapeur-et-haricots-verts', 'recette', 'Truite aux amandes, pommes vapeur et haricots verts', 'poisson', 'poelee', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Cuire les pommes de terre à la vapeur 20 min et les haricots verts 8 min à l’eau salée.","Saler, poivrer et fariner légèrement la truite.","La cuire 3 min côté peau puis 2 min de l’autre dans 2 cs d’huile à feu moyen-vif. Réserver au chaud.","Dans la même poêle, faire dorer les amandes 2 min dans le reste d’huile. Ajouter le jus du citron et le persil.","Napper la truite des amandes et servir avec les légumes."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'truite', 500::numeric, null, null),
  (1, 'amandes', 50::numeric, null, null),
  (2, 'farine', 2::numeric, 'cs', null),
  (3, 'citron', 1::numeric, null, null),
  (4, 'persil', 0.5::numeric, null, null),
  (5, 'pomme-de-terre', 800::numeric, null, null),
  (6, 'haricots-verts', 400::numeric, null, null),
  (7, 'huile-olive', 4::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'truite-aux-amandes-pommes-vapeur-et-haricots-verts' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('maquereaux-grilles-lentilles-vertes-a-la-moutarde', 'recette', 'Maquereaux grillés, lentilles vertes à la moutarde', 'poisson', 'grillade', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Cuire les lentilles rincées 25 min dans 3 fois leur volume d’eau avec la carotte en dés, l’oignon coupé en deux et le laurier. Saler en fin de cuisson.","Vinaigrette : échalote hachée, moutarde, vinaigre, 3 cs d’huile, sel et poivre.","Égoutter les lentilles, retirer l’oignon et le laurier, mélanger encore tièdes avec la vinaigrette et le persil.","Entailler la peau des maquereaux, saler. Les cuire 3 min côté peau dans 1 cs d’huile très chaude, puis 1 min de l’autre côté.","Servir les filets sur les lentilles avec des quartiers de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'maquereau', 500::numeric, null, null),
  (1, 'lentilles-vertes', 250::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'laurier', 1::numeric, null, null),
  (5, 'echalote', 1::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cs', null),
  (7, 'vinaigre', 2::numeric, 'cs', null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'citron', 1::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'maquereaux-grilles-lentilles-vertes-a-la-moutarde' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('maquereaux-au-four-moutarde-et-pommes-de-terre', 'recette', 'Maquereaux au four, moutarde et pommes de terre', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 210 °C. Couper les pommes de terre en rondelles de 5 mm et les oignons en quartiers.","Les mélanger avec l’huile, le thym, le sel et le poivre dans un grand plat. Cuire 20 min.","Badigeonner la chair des maquereaux de moutarde.","Poser les filets sur les pommes de terre avec les tomates cerises et des rondelles de citron. Cuire encore 12 min.","Parsemer de persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'maquereau', 500::numeric, null, null),
  (1, 'moutarde', 2::numeric, 'cs', null),
  (2, 'pomme-de-terre', 900::numeric, null, null),
  (3, 'oignon-rouge', 2::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'thym', 1::numeric, 'cc', null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'maquereaux-au-four-moutarde-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pates-completes-au-maquereau-tomates-et-capres', 'recette', 'Pâtes complètes au maquereau, tomates et câpres', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, true, true, null, array[]::text[], '["Cuire les pâtes.","Faire revenir l’ail émincé et le piment 1 min dans l’huile, ajouter les tomates et cuire 10 min.","Ajouter les câpres, les olives et le zeste du citron.","Égoutter le maquereau et l’émietter grossièrement dans la sauce, chauffer 2 min sans trop remuer.","Mélanger avec les pâtes, le jus du citron et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates-completes', 320::numeric, null, null),
  (1, 'maquereau-boite', 2::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'capres', 2::numeric, 'cs', null),
  (4, 'olives-noires', 40::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'piment', 1::numeric, 'pincee', null),
  (9, 'huile-olive', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-completes-au-maquereau-tomates-et-capres' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-de-pommes-de-terre-sardines-et-oignon-rouge', 'recette', 'Salade de pommes de terre, sardines et oignon rouge', 'poisson', 'salade', 'pommes de terre', array['printemps', 'ete']::text[], 4, 20, 20, true, false, null, array[]::text[], '["Cuire les pommes de terre en morceaux 15 min à l’eau salée, les haricots verts 8 min, les œufs 9 min.","Vinaigrette : moutarde, vinaigre, huile, sel et poivre. Y faire mariner l’oignon rouge émincé 10 min.","Mélanger les pommes de terre encore tièdes avec la vinaigrette (elles l’absorbent mieux).","Ajouter les haricots verts, les tomates cerises coupées et le persil.","Disposer les sardines égouttées et les œufs en quartiers par-dessus."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 800::numeric, null, null),
  (1, 'sardines-boite', 3::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'oeuf', 4::numeric, null, null),
  (4, 'haricots-verts', 250::numeric, null, null),
  (5, 'tomate-cerise', 200::numeric, null, null),
  (6, 'persil', 1::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cs', null),
  (8, 'vinaigre', 2::numeric, 'cs', null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-pommes-de-terre-sardines-et-oignon-rouge' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-nicoise', 'recette', 'Salade niçoise', 'poisson', 'salade', 'pommes de terre', array['ete']::text[], 4, 25, 15, true, false, null, array[]::text[], '["Cuire les pommes de terre en morceaux 15 min, les haricots verts 8 min et les œufs 9 min.","Vinaigrette : ail râpé, moutarde, vinaigre, huile, sel et poivre.","Couper les tomates en quartiers, l’oignon en fines rondelles.","Disposer la salade, les pommes de terre, les haricots, les tomates, le thon émietté, les olives et les œufs.","Arroser de vinaigrette et parsemer de basilic."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'thon-boite', 2::numeric, null, null),
  (1, 'pomme-de-terre', 500::numeric, null, null),
  (2, 'haricots-verts', 300::numeric, null, null),
  (3, 'oeuf', 4::numeric, null, null),
  (4, 'tomate', 500::numeric, null, null),
  (5, 'salade', 1::numeric, null, null),
  (6, 'olives-noires', 60::numeric, null, null),
  (7, 'oignon-rouge', 1::numeric, null, null),
  (8, 'ail', 1::numeric, null, null),
  (9, 'vinaigre', 2::numeric, 'cs', null),
  (10, 'moutarde', 1::numeric, 'cc', null),
  (11, 'basilic', 0.5::numeric, null, null),
  (12, 'huile-olive', 4::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-nicoise' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('salade-toscane-de-haricots-blancs-au-thon', 'recette', 'Salade toscane de haricots blancs au thon', 'poisson', 'salade', 'haricots', array['printemps', 'ete']::text[], 4, 15, 0, true, false, null, array[]::text[], '["Rincer et égoutter les haricots.","Émincer finement l’oignon rouge et le céleri, couper les tomates en deux.","Vinaigrette : jus du citron, 3 cs d’huile, romarin, sel et poivre.","Mélanger les haricots, l’oignon, le céleri, les tomates, le thon émietté et la vinaigrette. Laisser reposer 10 min.","Griller les tranches de pain, les frotter d’ail et les arroser du reste d’huile.","Servir sur la roquette avec le pain."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-blancs', 2::numeric, null, null),
  (1, 'thon-boite', 2::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'tomate-cerise', 250::numeric, null, null),
  (4, 'roquette', 100::numeric, null, null),
  (5, 'celeri', 2::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'romarin', 0.5::numeric, 'cc', null),
  (8, 'pain-campagne', 200::numeric, null, null),
  (9, 'ail', 1::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-toscane-de-haricots-blancs-au-thon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poisson-pane-au-four-frites-de-patate-douce-et-petits-pois-a-la-menthe', 'recette', 'Poisson pané au four, frites de patate douce et petits pois à la menthe', 'poisson', 'roti-four', 'patate douce', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, true, true, null, array['four']::text[], '["Préchauffer le four à 220 °C. Couper les patates douces en frites, les mélanger avec 2 cs d’huile et ½ cc de sel, cuire 30 min sur une plaque.","Couper le poisson en bâtonnets, saler et poivrer. Les passer dans la farine, l’œuf battu puis la chapelure mélangée au paprika.","Les poser sur une plaque, arroser du reste d’huile et cuire 15 min, en les retournant à mi-cuisson.","Cuire les petits pois 5 min, les écraser grossièrement avec la menthe, un filet de citron et du sel.","Sauce : spécialité au soja, câpres hachées et jus d’½ citron.","Servir le poisson avec les frites, les petits pois et la sauce."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lieu-noir', 600::numeric, null, null),
  (1, 'oeuf', 2::numeric, null, null),
  (2, 'farine', 40::numeric, null, null),
  (3, 'chapelure', 100::numeric, null, null),
  (4, 'paprika', 1::numeric, 'cc', null),
  (5, 'patate-douce', 800::numeric, null, null),
  (6, 'petits-pois', 400::numeric, null, null),
  (7, 'menthe', 0.5::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'soja-nature', 100::numeric, null, null),
  (10, 'capres', 1::numeric, 'cs', null),
  (11, 'huile-olive', 4::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poisson-pane-au-four-frites-de-patate-douce-et-petits-pois-a-la-menthe' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('lieu-noir-sauce-vierge-semoule-et-courgettes', 'recette', 'Lieu noir sauce vierge, semoule et courgettes', 'poisson', 'poelee', 'semoule', array['ete']::text[], 4, 20, 15, true, true, null, array[]::text[], '["Sauce vierge : couper les tomates en petits dés, ajouter l’échalote hachée, le basilic ciselé, les olives, le jus du citron, 4 cs d’huile, sel et poivre. Laisser reposer.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile.","Faire sauter les courgettes en dés 6 min avec une pincée de sel, les mélanger à la semoule.","Saler le poisson, le cuire 3 min de chaque côté dans le reste d’huile.","Servir le poisson sur la semoule, nappé de sauce vierge."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lieu-noir', 600::numeric, null, null),
  (1, 'tomate', 400::numeric, null, null),
  (2, 'echalote', 1::numeric, null, null),
  (3, 'basilic', 1::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'olives-noires', 40::numeric, null, null),
  (6, 'courgette', 500::numeric, null, null),
  (7, 'semoule', 250::numeric, null, null),
  (8, 'huile-olive', 6::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lieu-noir-sauce-vierge-semoule-et-courgettes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('curry-de-poisson-au-lait-de-coco-et-patate-douce', 'recette', 'Curry de poisson au lait de coco et patate douce', 'poisson', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans l’huile. Ajouter les épices 1 min.","Ajouter la patate douce en cubes de 2 cm, les tomates et le lait de coco. Saler et cuire 15 min.","Cuire le riz.","Ajouter le poisson en gros morceaux et les épinards, cuire 6 min à feu doux sans trop remuer pour ne pas casser le poisson.","Ajouter le jus du citron vert et la coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lieu-noir', 600::numeric, null, null),
  (1, 'patate-douce', 400::numeric, null, null),
  (2, 'lait-coco', 400::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'curry', 2::numeric, 'cc', null),
  (8, 'curcuma', 1::numeric, 'cc', null),
  (9, 'epinards-frais', 100::numeric, null, null),
  (10, 'citron-vert', 1::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'riz', 280::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-de-poisson-au-lait-de-coco-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('tacos-de-poisson-chou-rouge-et-sauce-citron-vert', 'recette', 'Tacos de poisson, chou rouge et sauce citron vert', 'poisson', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 10, true, true, null, array[]::text[], '["Salade : émincer très finement le chou rouge, râper la carotte, mélanger avec le jus d’1 citron vert et une pincée de sel.","Sauce : spécialité au soja, zeste et jus d’1 citron vert, coriandre hachée, sel.","Couper le poisson en morceaux, saler, les rouler dans la farine mélangée au cumin et au paprika fumé.","Les cuire 2 min de chaque côté dans l’huile chaude.","Réchauffer les tortillas, couper l’avocat en lamelles.","Garnir : salade de chou, poisson, avocat, sauce et un filet de citron vert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 500::numeric, null, null),
  (1, 'tortilla', 8::numeric, null, null),
  (2, 'chou-rouge', 0.25::numeric, null, null),
  (3, 'carotte', 150::numeric, null, null),
  (4, 'avocat', 2::numeric, null, null),
  (5, 'citron-vert', 3::numeric, null, null),
  (6, 'soja-nature', 150::numeric, null, null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'paprika-fume', 1::numeric, 'cc', null),
  (9, 'coriandre', 1::numeric, null, null),
  (10, 'farine', 2::numeric, 'cs', null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tacos-de-poisson-chou-rouge-et-sauce-citron-vert' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('merlu-en-sauce-verte-pommes-de-terre', 'recette', 'Merlu en sauce verte, pommes de terre', 'poisson', 'mijote', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Éplucher les pommes de terre, les couper en rondelles épaisses et les cuire 15 min à l’eau salée.","Dans une sauteuse, faire revenir l’ail émincé dans l’huile à feu doux 2 min sans colorer.","Ajouter la farine, remuer, puis le vin blanc et 20 cl d’eau avec le bouillon. Cuire 3 min en remuant : la sauce épaissit.","Ajouter le merlu en morceaux, les petits pois et les pommes de terre égouttées. Couvrir et cuire 8 min à feu doux en secouant la sauteuse de temps en temps.","Ajouter beaucoup de persil haché et le jus du citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'merlu', 600::numeric, null, null),
  (1, 'pomme-de-terre', 800::numeric, null, null),
  (2, 'ail', 4::numeric, null, null),
  (3, 'persil', 1::numeric, null, null),
  (4, 'vin-blanc', 150::numeric, null, null),
  (5, 'petits-pois', 200::numeric, null, null),
  (6, 'farine', 1::numeric, 'cs', null),
  (7, 'bouillon', 1::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'merlu-en-sauce-verte-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('cabillaud-au-gingembre-en-papillote-riz-et-pak-choi', 'recette', 'Cabillaud au gingembre en papillote, riz et pak choï', 'poisson', 'papillote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Cuire le riz.","Couper le gingembre en fins bâtonnets, l’ail en lamelles et l’oignon nouveau en tronçons.","Poser chaque morceau de cabillaud sur une feuille de papier cuisson, ajouter gingembre, ail, oignon, 1 cs de sauce soja et quelques gouttes d’huile de sésame. Fermer.","Cuire 12 à 15 min.","Pendant ce temps, faire sauter les pak choïs coupés en quatre 4 min dans l’huile neutre avec 2 cs d’eau.","Servir avec le riz, la coriandre et le citron vert."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 550::numeric, null, null),
  (1, 'gingembre', 30::numeric, null, null),
  (2, 'ail', 2::numeric, null, null),
  (3, 'oignon-nouveau', 3::numeric, null, null),
  (4, 'sauce-soja', 4::numeric, 'cs', null),
  (5, 'huile-sesame', 1::numeric, 'cs', null),
  (6, 'citron-vert', 1::numeric, null, null),
  (7, 'pak-choi', 3::numeric, null, null),
  (8, 'riz', 280::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-au-gingembre-en-papillote-riz-et-pak-choi' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('kedgeree-riz-au-haddock-curry-et-oeufs', 'recette', 'Kedgeree (riz au haddock, curry et œufs)', 'poisson', 'riz-plat', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array[]::text[], '["Pocher le haddock 8 min dans le lait et 20 cl d’eau avec le laurier, sans bouillir. L’égoutter en gardant le liquide, l’effeuiller.","Cuire les œufs 8 min, les écaler.","Faire revenir l’oignon haché dans l’huile 5 min, ajouter le curry et le curcuma 1 min.","Ajouter le riz, remuer, puis 50 cl du liquide de pochage. Couvrir et cuire 12 min.","Ajouter les petits pois et le haddock, réchauffer 3 min.","Servir avec les œufs en quartiers, le persil et le citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haddock', 400::numeric, null, null),
  (1, 'riz', 300::numeric, null, null),
  (2, 'oeuf', 4::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'curry', 2::numeric, 'cc', null),
  (5, 'curcuma', 0.5::numeric, 'cc', null),
  (6, 'petits-pois', 200::numeric, null, null),
  (7, 'lait-sans-lactose', 300::numeric, null, null),
  (8, 'laurier', 1::numeric, null, null),
  (9, 'citron', 1::numeric, null, null),
  (10, 'persil', 0.5::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'kedgeree-riz-au-haddock-curry-et-oeufs' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('soupe-de-poisson-facon-bouillabaisse-croutons-a-l-ail', 'recette', 'Soupe de poisson façon bouillabaisse, croûtons à l’ail', 'poisson', 'soupe', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, true, true, null, array[]::text[], '["Faire revenir l’oignon, le poireau et le fenouil émincés 6 min dans 2 cs d’huile, ajouter 2 gousses d’ail.","Ajouter les tomates, le curcuma (il remplace le safran), le paprika, une bande de zeste d’orange, le bouillon et 1,2 L d’eau. Cuire 15 min.","Ajouter les pommes de terre en rondelles fines et cuire 12 min.","Ajouter le poisson en morceaux et les crevettes, cuire 5 min à frémissement.","Griller le pain, le frotter avec la dernière gousse d’ail et l’arroser du reste d’huile.","Servir la soupe brûlante avec les croûtons."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lieu-noir', 400::numeric, null, null),
  (1, 'crevettes-crues', 200::numeric, null, null),
  (2, 'pomme-de-terre', 400::numeric, null, null),
  (3, 'fenouil', 1::numeric, null, null),
  (4, 'poireau', 1::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 3::numeric, null, null),
  (7, 'tomates-concassees', 1::numeric, null, null),
  (8, 'orange', 1::numeric, null, null),
  (9, 'curcuma', 0.5::numeric, 'cc', null),
  (10, 'paprika', 1::numeric, 'cc', null),
  (11, 'bouillon', 2::numeric, null, null),
  (12, 'pain-campagne', 200::numeric, null, null),
  (13, 'huile-olive', 4::numeric, 'cs', null),
  (14, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-de-poisson-facon-bouillabaisse-croutons-a-l-ail' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('soupe-thaie-aux-crevettes-et-nouilles-tom-yum', 'recette', 'Soupe thaïe aux crevettes et nouilles (tom yum)', 'poisson', 'soupe', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Porter à ébullition 1,5 L d’eau avec le bouillon, la citronnelle écrasée et le gingembre tranché. Laisser infuser 10 min.","Ajouter le concentré, les champignons émincés et le piment, cuire 5 min.","Ajouter les tomates cerises, la sauce poisson et la cassonade.","Faire tremper les nouilles selon le paquet, les répartir dans les bols.","Ajouter les crevettes au bouillon et cuire 3 min. Hors du feu, ajouter le jus des citrons verts. Goûter : piquant, acide et salé.","Verser sur les nouilles et ajouter beaucoup de coriandre."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 400::numeric, null, null),
  (1, 'nouilles-riz', 200::numeric, null, null),
  (2, 'citronnelle', 2::numeric, null, null),
  (3, 'gingembre', 30::numeric, null, null),
  (4, 'champignon', 250::numeric, null, null),
  (5, 'tomate-cerise', 200::numeric, null, null),
  (6, 'concentre-tomate', 1::numeric, 'cs', null),
  (7, 'sauce-poisson', 4::numeric, 'cs', null),
  (8, 'citron-vert', 3::numeric, null, null),
  (9, 'cassonade', 1::numeric, 'cc', null),
  (10, 'coriandre', 1::numeric, null, null),
  (11, 'bouillon', 2::numeric, null, null),
  (12, 'piment', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-thaie-aux-crevettes-et-nouilles-tom-yum' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('poisson-a-la-chermoula-carottes-et-pois-chiches-rotis', 'recette', 'Poisson à la chermoula, carottes et pois chiches rôtis', 'poisson', 'roti-four', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, true, true, null, array['four']::text[], '["Chermoula : hacher finement la coriandre et le persil, ajouter l’ail râpé, le cumin, le paprika, le jus d’1 citron, 4 cs d’huile et ½ cc de sel.","Préchauffer le four à 210 °C. Couper les carottes en bâtonnets et l’oignon en quartiers, les mélanger avec les pois chiches égouttés, 2 cs d’huile, la moitié de la chermoula et le reste de sel. Rôtir 20 min.","Badigeonner le poisson du reste de chermoula.","Le poser sur les légumes et cuire encore 12 min.","Préparer la semoule avec le même volume d’eau bouillante salée.","Servir avec des quartiers du 2e citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 550::numeric, null, null),
  (1, 'coriandre', 1::numeric, null, null),
  (2, 'persil', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'cumin', 2::numeric, 'cc', null),
  (5, 'paprika', 2::numeric, 'cc', null),
  (6, 'citron', 2::numeric, null, null),
  (7, 'carotte', 600::numeric, null, null),
  (8, 'pois-chiches', 1::numeric, null, null),
  (9, 'oignon-rouge', 1::numeric, null, null),
  (10, 'semoule', 220::numeric, null, null),
  (11, 'huile-olive', 6::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poisson-a-la-chermoula-carottes-et-pois-chiches-rotis' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('dahl-de-lentilles-corail-au-saumon', 'recette', 'Dahl de lentilles corail au saumon', 'poisson', 'dahl', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans 1 cs d’huile, ajouter les épices 1 min.","Ajouter les lentilles rincées, les tomates, le lait de coco et 50 cl d’eau. Saler et cuire 20 min en remuant.","Cuire le riz.","Saisir le saumon en cubes 1 min par face dans le reste d’huile.","Ajouter les épinards au dahl, puis poser le saumon dessus 3 min à couvert.","Ajouter le jus du citron et servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 400::numeric, null, null),
  (1, 'lentilles-corail', 250::numeric, null, null),
  (2, 'lait-coco', 200::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'curcuma', 1::numeric, 'cc', null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'garam-masala', 1::numeric, 'cc', null),
  (10, 'epinards-frais', 150::numeric, null, null),
  (11, 'citron', 1::numeric, null, null),
  (12, 'riz', 220::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dahl-de-lentilles-corail-au-saumon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('frittata-au-saumon-fume-et-pommes-de-terre', 'recette', 'Frittata au saumon fumé et pommes de terre', 'poisson', 'omelette', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, true, true, null, array['four']::text[], '["Cuire les pommes de terre en rondelles 10 min à l’eau salée.","Les faire dorer 5 min dans 2 cs d’huile avec l’oignon émincé, dans une poêle allant au four. Ajouter les épinards 1 min.","Battre les œufs avec l’aneth et le poivre, ajouter le saumon en lanières.","Verser sur les légumes, cuire 8 min à feu doux à couvert.","Finir 5 min sous le gril du four pour dorer le dessus (ou retourner sur une assiette et cuire 3 min).","Servir en parts avec la salade assaisonnée."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'saumon-fume', 120::numeric, null, null),
  (2, 'pomme-de-terre', 500::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'epinards-frais', 100::numeric, null, null),
  (5, 'aneth', 0.5::numeric, null, null),
  (6, 'salade', 1::numeric, null, null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'poivre', 0.5::numeric, 'cc', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'frittata-au-saumon-fume-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('pizza-au-thon-oignon-rouge-et-olives', 'recette', 'Pizza au thon, oignon rouge et olives', 'poisson', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque dedans.","Mélanger le coulis avec l’origan et 1 cs d’huile.","Étaler les pâtes, napper de sauce, répartir le thon émietté, l’oignon en fines lamelles, les olives, les câpres et la mozzarella égouttée.","Cuire 12 à 15 min sur la plaque chaude.","Ajouter la roquette et un filet d’huile."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-pizza', 2::numeric, null, null),
  (1, 'coulis-tomate', 250::numeric, null, null),
  (2, 'thon-boite', 2::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'olives-noires', 60::numeric, null, null),
  (5, 'mozzarella', 250::numeric, null, null),
  (6, 'capres', 1::numeric, 'cs', null),
  (7, 'origan', 1::numeric, 'cc', null),
  (8, 'roquette', 60::numeric, null, null),
  (9, 'huile-olive', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pizza-au-thon-oignon-rouge-et-olives' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('moqueca-ragout-bresilien-de-poisson-au-lait-de-coco', 'recette', 'Moqueca (ragoût brésilien de poisson au lait de coco)', 'poisson', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 25, true, true, null, array[]::text[], '["Mariner le poisson en morceaux et les crevettes avec le jus d’1 citron vert, l’ail râpé et ½ cc de sel 15 min.","Dans une cocotte, faire revenir un oignon émincé 4 min dans l’huile avec le paprika et le cumin.","Disposer en couches les rondelles de l’autre oignon et des tomates, puis le poisson et les crevettes.","Verser le lait de coco, ajouter le piment, couvrir et cuire 15 min à feu doux sans remuer.","Cuire le riz.","Ajouter le jus du 2e citron vert et la coriandre. Servir avec le riz."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 400::numeric, null, null),
  (1, 'crevettes-crues', 200::numeric, null, null),
  (2, 'tomate', 400::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'lait-coco', 400::numeric, null, null),
  (6, 'paprika', 2::numeric, 'cc', null),
  (7, 'cumin', 0.5::numeric, 'cc', null),
  (8, 'citron-vert', 2::numeric, null, null),
  (9, 'coriandre', 1::numeric, null, null),
  (10, 'riz', 280::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null),
  (13, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'moqueca-ragout-bresilien-de-poisson-au-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('orzo-aux-crevettes-tomate-et-feta-au-four', 'recette', 'Orzo aux crevettes, tomate et feta au four', 'poisson', 'gratin', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 30, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C.","Dans une sauteuse allant au four, faire revenir l’oignon et l’ail hachés 4 min dans l’huile. Ajouter l’orzo et remuer 1 min.","Ajouter les tomates, l’origan, le piment, le bouillon émietté et 50 cl d’eau. Cuire 8 min en remuant.","Ajouter les épinards et les crevettes en les enfonçant un peu, émietter la feta par-dessus.","Enfourner 12 min.","Ajouter le zeste du citron et le persil."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'orzo', 280::numeric, null, null),
  (1, 'crevettes-crues', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'origan', 1::numeric, 'cc', null),
  (6, 'feta', 150::numeric, null, null),
  (7, 'epinards-frais', 100::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'persil', 0.5::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'piment', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'orzo-aux-crevettes-tomate-et-feta-au-four' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('saumon-roti-miel-moutarde-petit-epeautre-et-brocoli', 'recette', 'Saumon rôti miel-moutarde, petit épeautre et brocoli', 'poisson', 'roti-four', 'épeautre', array['automne', 'hiver']::text[], 4, 15, 35, true, true, null, array['four']::text[], '["Cuire le petit épeautre 30 à 35 min dans 3 fois son volume d’eau salée.","Préchauffer le four à 200 °C.","Mélanger le miel, la moutarde et la sauce soja. En badigeonner le saumon.","Mettre le brocoli en fleurettes sur une plaque avec 2 cs d’huile et le sel, enfourner 8 min.","Ajouter le saumon sur la plaque et cuire encore 12 min.","Mélanger l’épeautre avec le jus du citron et le reste d’huile. Servir avec le saumon, le brocoli et les amandes grillées."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'miel', 1::numeric, 'cs', null),
  (2, 'moutarde-ancienne', 2::numeric, 'cs', null),
  (3, 'sauce-soja', 1::numeric, 'cs', null),
  (4, 'epeautre', 250::numeric, null, null),
  (5, 'brocoli', 500::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'amandes', 30::numeric, null, null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-roti-miel-moutarde-petit-epeautre-et-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('gnocchis-au-saumon-epinards-et-creme-de-riz', 'recette', 'Gnocchis au saumon, épinards et crème de riz', 'poisson', 'poelee', 'gnocchis', array['automne', 'hiver']::text[], 4, 10, 15, true, true, null, array[]::text[], '["Faire dorer les gnocchis 6 min dans 1 cs d’huile à feu moyen-vif. Réserver.","Saisir le saumon en cubes 2 min dans le reste d’huile, réserver.","Faire revenir l’ail 30 s, ajouter les épinards et laisser tomber 1 min.","Ajouter la crème de riz, le zeste du citron, le sel et le poivre, cuire 2 min.","Remettre les gnocchis et le saumon, mélanger délicatement. Ajouter le parmesan, l’aneth et un filet de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'gnocchi', 600::numeric, null, null),
  (1, 'saumon', 400::numeric, null, null),
  (2, 'epinards-frais', 200::numeric, null, null),
  (3, 'creme-riz', 200::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'parmesan', 30::numeric, null, null),
  (7, 'aneth', 0.5::numeric, null, null),
  (8, 'huile-olive', 2::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gnocchis-au-saumon-epinards-et-creme-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, lunchbox, reheats, vessel, equipment, steps, is_seed)
values ('galettes-de-sarrasin-au-saumon-fume-et-poireaux', 'recette', 'Galettes de sarrasin au saumon fumé et poireaux', 'poisson', 'galettes', 'sarrasin', array['automne', 'hiver']::text[], 4, 15, 20, true, true, null, array[]::text[], '["Faire fondre les poireaux émincés 12 min à couvert dans 1 cs d’huile. Ajouter la crème de riz, le zeste de citron, sel et poivre.","Chauffer une galette dans une grande poêle huilée. Étaler des poireaux, casser un œuf au centre (pour 4 galettes) ou parsemer de saumon (pour les 2 autres).","Cuire 3 min à couvert jusqu’à ce que le blanc soit pris.","Ajouter le saumon fumé en lanières et l’aneth, replier les bords.","Servir avec la salade et un filet de citron."]'::jsonb, true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'galette-sarrasin', 6::numeric, null, null),
  (1, 'saumon-fume', 120::numeric, null, null),
  (2, 'poireau', 3::numeric, null, null),
  (3, 'creme-riz', 150::numeric, null, null),
  (4, 'oeuf', 4::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'aneth', 0.5::numeric, null, null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'galettes-de-sarrasin-au-saumon-fume-et-poireaux' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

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
