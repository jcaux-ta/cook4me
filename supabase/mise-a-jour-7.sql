-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.
-- À lancer après la mise à jour 6 (valeurs nutritionnelles).
-- 46 recettes rapides de 30 min au plus, et les ingrédients qui leur manquent.

begin;

insert into ingredients (id, name, aisle, unit, price, pack_size, pack_label, is_staple, is_seasoning, plural_name, piece_singular, piece_plural, grams_per_cc, kcal, protein_g, carbs_g, fat_g, fiber_g, unit_weight, food_group) values
  ('poulet-filet', 'Filets de poulet', 'Boucherie et volaille', 'g', 11.5, 500, 'barquette de 500 g', false, false, null, null, null, null, 121, 23.5, 0, 2.9, 0, null, 'volaille'),
  ('dinde-escalope', 'Escalopes de dinde', 'Boucherie et volaille', 'g', 12, 500, 'barquette de 500 g', false, false, null, null, null, null, 107, 24, 0, 1.2, 0, null, 'volaille'),
  ('boeuf-hache', 'Bœuf haché 5 %', 'Boucherie et volaille', 'g', 12.5, 500, 'barquette de 500 g', false, false, null, null, null, null, 125, 21, 0, 4.6, 0, null, 'viande-rouge'),
  ('porc-emince', 'Émincé de porc', 'Boucherie et volaille', 'g', 10, 500, 'barquette de 500 g', false, false, null, null, null, null, 140, 21, 0, 6.2, 0, null, 'porc'),
  ('boeuf-steak', 'Pavés de bœuf (rumsteck)', 'Boucherie et volaille', 'g', 24, 500, 'barquette de 4 pavés (500 g)', false, false, null, null, null, null, 130, 22, 0, 4.5, 0, null, 'viande-rouge'),
  ('agneau-hache', 'Agneau haché', 'Boucherie et volaille', 'g', 17, 400, 'barquette de 400 g', false, false, null, null, null, null, 230, 17, 0, 18, 0, null, 'viande-rouge'),
  ('cabillaud', 'Dos de cabillaud (surgelé)', 'Surgelés', 'g', 17, 600, 'sachet de 600 g', false, false, null, null, null, null, 82, 18.5, 0, 0.7, 0, null, 'poisson-maigre'),
  ('saumon', 'Pavés de saumon (surgelés)', 'Surgelés', 'g', 19, 500, 'sachet de 4 pavés (500 g)', false, false, null, null, null, null, 200, 20, 0, 13.5, 0, null, 'poisson-gras'),
  ('thon-boite', 'Thon au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 140 g égouttés', false, false, null, 'boîte', 'boîtes', null, 110, 26, 0, 1, 0, 140, 'poisson-maigre'),
  ('sardines-boite', 'Sardines à l’huile d’olive', 'Conserves et bocaux', 'piece', 1.6, 1, 'boîte de 135 g', false, false, null, 'boîte', 'boîtes', null, 210, 24, 0, 12.5, 0, 100, 'poisson-gras'),
  ('lieu-noir', 'Filets de lieu noir (surgelés)', 'Surgelés', 'g', 10, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 82, 18.5, 0, 0.9, 0, null, 'poisson-maigre'),
  ('merlu', 'Filets de merlu (surgelés)', 'Surgelés', 'g', 12, 800, 'sachet de 800 g', false, false, null, null, null, null, 85, 17.5, 0, 1.6, 0, null, 'poisson-maigre'),
  ('saumon-fume', 'Saumon fumé', 'Poissonnerie', 'g', 35, 120, 'paquet de 4 tranches (120 g)', false, false, null, null, null, null, 180, 22, 0.5, 10, 0, null, 'poisson-gras'),
  ('truite', 'Pavés de truite', 'Poissonnerie', 'g', 24, 250, 'barquette de 2 pavés (250 g)', false, false, null, null, null, null, 150, 20, 0, 7.8, 0, null, 'poisson-gras'),
  ('maquereau', 'Filets de maquereau frais', 'Poissonnerie', 'g', 15, 400, 'barquette de 4 filets (400 g)', false, false, null, null, null, null, 200, 18.5, 0, 14, 0, null, 'poisson-gras'),
  ('crevettes-crues', 'Crevettes crues décortiquées (surgelées)', 'Surgelés', 'g', 20, 400, 'sachet de 400 g', false, false, null, null, null, null, 80, 18, 0.5, 0.8, 0, null, 'fruits-de-mer'),
  ('maquereau-boite', 'Filets de maquereau au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 169 g', false, false, null, 'boîte', 'boîtes', null, 190, 20, 1, 12, 0, 120, 'poisson-gras'),
  ('oignon', 'Oignon', 'Fruits et légumes', 'piece', 0.2, 8, 'filet de 1 kg', false, false, 'Oignons', null, null, null, 40, 1.2, 7, 0.2, 1.7, 120, 'legume'),
  ('oignon-rouge', 'Oignon rouge', 'Fruits et légumes', 'piece', 0.3, 4, 'filet de 500 g', false, false, 'Oignons rouges', null, null, null, 40, 1.2, 7.5, 0.2, 1.7, 120, 'legume'),
  ('echalote', 'Échalote', 'Fruits et légumes', 'piece', 0.2, 12, 'filet de 500 g', false, false, 'Échalotes', null, null, null, 70, 2.5, 14, 0.1, 3, 30, 'legume'),
  ('oignon-nouveau', 'Oignon nouveau (cébette)', 'Fruits et légumes', 'piece', 0.4, 5, 'botte de 5', false, false, 'Oignons nouveaux', null, null, null, 30, 1.5, 5, 0.2, 2, 100, 'legume'),
  ('ail', 'Ail', 'Fruits et légumes', 'piece', 0.07, 30, 'filet de 3 têtes', false, false, null, 'gousse', 'gousses', null, 130, 6, 27, 0.5, 2, 5, 'condiment'),
  ('gingembre', 'Gingembre frais', 'Fruits et légumes', 'g', 8, null, 'au poids', false, false, null, null, null, null, 70, 1.8, 15, 0.8, 2, null, 'condiment'),
  ('carotte', 'Carottes', 'Fruits et légumes', 'g', 1.4, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 36, 0.8, 7.6, 0.2, 2.7, null, 'legume'),
  ('pomme-de-terre', 'Pommes de terre', 'Fruits et légumes', 'g', 1.4, 2500, 'filet de 2,5 kg', false, false, null, null, null, null, 80, 2, 17, 0.1, 1.8, null, 'feculent'),
  ('patate-douce', 'Patates douces', 'Fruits et légumes', 'g', 3, null, 'au poids', false, false, null, null, null, null, 86, 1.6, 20, 0.1, 3, null, 'feculent'),
  ('courgette', 'Courgettes', 'Fruits et légumes', 'g', 2.8, null, 'au poids', false, false, null, null, null, null, 17, 1.2, 2.5, 0.3, 1.1, null, 'legume'),
  ('tomate', 'Tomates', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null, 20, 0.9, 3, 0.2, 1.2, null, 'legume'),
  ('tomate-cerise', 'Tomates cerises', 'Fruits et légumes', 'g', 7, 250, 'barquette de 250 g', false, false, null, null, null, null, 22, 0.9, 3.3, 0.2, 1.3, null, 'legume'),
  ('champignon', 'Champignons de Paris', 'Fruits et légumes', 'g', 5, 500, 'barquette de 500 g', false, false, null, null, null, null, 22, 3, 0.5, 0.3, 1.5, null, 'legume'),
  ('brocoli', 'Brocoli', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null, 34, 2.8, 4, 0.4, 2.6, null, 'legume'),
  ('chou-fleur', 'Chou-fleur', 'Fruits et légumes', 'piece', 2.5, 1, 'pièce', false, false, 'Choux-fleurs', null, null, null, 25, 2, 3, 0.3, 2, 700, 'legume'),
  ('chou-rouge', 'Chou rouge', 'Fruits et légumes', 'piece', 1.8, 1, 'pièce', false, false, 'Choux rouges', null, null, null, 30, 1.5, 5, 0.2, 2.5, 1000, 'legume'),
  ('chou-chinois', 'Chou chinois', 'Fruits et légumes', 'piece', 2, 1, 'pièce', false, false, 'Choux chinois', null, null, null, 15, 1.2, 2, 0.2, 1.2, 800, 'legume'),
  ('pak-choi', 'Pak choï', 'Fruits et légumes', 'piece', 1.2, 1, 'pièce', false, false, 'Pak choïs', null, null, null, 13, 1.5, 1.2, 0.2, 1, 200, 'legume'),
  ('poireau', 'Poireau', 'Fruits et légumes', 'piece', 0.8, 3, 'botte de 3', false, false, 'Poireaux', null, null, null, 30, 1.5, 4.5, 0.3, 2, 200, 'legume'),
  ('navet', 'Navets', 'Fruits et légumes', 'g', 2.5, null, 'au poids', false, false, null, null, null, null, 20, 0.9, 3.5, 0.1, 2, null, 'legume'),
  ('betterave', 'Betteraves cuites', 'Fruits et légumes', 'g', 3, 500, 'sachet de 500 g', false, false, null, null, null, null, 40, 1.5, 7.5, 0.1, 2, null, 'legume'),
  ('concombre', 'Concombre', 'Fruits et légumes', 'piece', 0.9, 1, 'pièce', false, false, 'Concombres', null, null, null, 13, 0.6, 2, 0.1, 0.7, 350, 'legume'),
  ('salade', 'Salade (laitue, batavia)', 'Fruits et légumes', 'piece', 1.1, 1, 'pièce', false, false, 'Salades', null, null, null, 15, 1.3, 1.5, 0.2, 1.3, 300, 'legume'),
  ('roquette', 'Roquette', 'Fruits et légumes', 'g', 13, 125, 'sachet de 125 g', false, false, null, null, null, null, 25, 2.6, 2, 0.7, 1.6, null, 'legume'),
  ('germes-soja', 'Pousses de soja (haricot mungo)', 'Fruits et légumes', 'g', 6, 250, 'barquette de 250 g', false, false, null, null, null, null, 30, 3, 3, 0.2, 1.2, null, 'legume'),
  ('avocat', 'Avocat', 'Fruits et légumes', 'piece', 1, 1, 'pièce', false, false, 'Avocats', null, null, null, 170, 2, 1.5, 17, 5, 150, 'fruit'),
  ('fenouil', 'Fenouil', 'Fruits et légumes', 'piece', 1.3, 1, 'pièce', false, false, 'Fenouils', null, null, null, 20, 1.2, 3, 0.2, 2.5, 300, 'legume'),
  ('epinards-frais', 'Pousses d’épinards', 'Fruits et légumes', 'g', 10, 200, 'sachet de 200 g', false, false, null, null, null, null, 25, 2.9, 1.4, 0.4, 2.2, null, 'legume'),
  ('citron', 'Citron', 'Fruits et légumes', 'piece', 0.5, 1, 'pièce', false, false, 'Citrons', null, null, null, 30, 0.5, 3, 0.3, 1.5, 60, 'fruit'),
  ('citron-vert', 'Citron vert', 'Fruits et légumes', 'piece', 0.45, 1, 'pièce', false, false, 'Citrons verts', null, null, null, 30, 0.5, 3, 0.2, 1.5, 40, 'fruit'),
  ('pomme', 'Pomme', 'Fruits et légumes', 'piece', 0.4, 1, 'pièce', false, false, 'Pommes', null, null, null, 54, 0.3, 12, 0.3, 2, 150, 'fruit'),
  ('persil', 'Persil plat', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null, 40, 3, 4, 0.5, 4, 30, 'herbe'),
  ('coriandre', 'Coriandre fraîche', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null, 25, 2, 1, 0.5, 3, 30, 'herbe'),
  ('basilic', 'Basilic frais', 'Fruits et légumes', 'piece', 1.5, 1, 'botte', false, false, null, 'botte', 'bottes', null, 25, 3, 1, 0.6, 2, 30, 'herbe'),
  ('ciboulette', 'Ciboulette', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null, 30, 3, 2, 0.7, 2.5, 25, 'herbe'),
  ('menthe', 'Menthe fraîche', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null, 45, 3.5, 5, 0.7, 7, 30, 'herbe'),
  ('aneth', 'Aneth', 'Fruits et légumes', 'piece', 1, 1, 'botte', false, false, null, 'botte', 'bottes', null, 40, 3.5, 4, 1, 2, 25, 'herbe'),
  ('epinards-surgeles', 'Épinards hachés (surgelés)', 'Surgelés', 'g', 3, 750, 'sachet de 750 g', false, false, null, null, null, null, 25, 3, 1, 0.4, 2.5, null, 'legume'),
  ('haricots-verts', 'Haricots verts (surgelés)', 'Surgelés', 'g', 3, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 30, 1.8, 4, 0.2, 3, null, 'legume'),
  ('petits-pois', 'Petits pois (surgelés)', 'Surgelés', 'g', 2.8, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 70, 5.5, 9, 0.4, 5, null, 'legume'),
  ('edamame', 'Edamame écossés (surgelés)', 'Surgelés', 'g', 9, 400, 'sachet de 400 g', false, false, null, null, null, null, 120, 11, 9, 5, 5, null, 'soja'),
  ('oeuf', 'Œuf', 'Crèmerie et fromages', 'piece', 0.32, 6, 'boîte de 6', false, false, 'Œufs', null, null, null, 140, 12.5, 0.3, 10, 0, 55, 'oeuf'),
  ('creme-riz', 'Crème de riz (cuisine)', 'Crèmerie et fromages', 'ml', 8, 200, 'brique de 20 cl', false, false, null, null, null, null, 120, 0.5, 6, 10.5, 0.2, null, 'matiere-grasse'),
  ('emmental', 'Emmental râpé', 'Crèmerie et fromages', 'g', 10, 200, 'sachet de 200 g', false, false, null, null, null, null, 380, 28, 0, 29, 0, null, 'fromage'),
  ('parmesan', 'Parmesan râpé', 'Crèmerie et fromages', 'g', 22, 100, 'sachet de 100 g', false, false, null, null, null, null, 400, 34, 0, 29, 0, null, 'fromage'),
  ('comte', 'Comté râpé', 'Crèmerie et fromages', 'g', 19, 150, 'sachet de 150 g', false, false, null, null, null, null, 410, 28, 0, 33, 0, null, 'fromage'),
  ('feta', 'Feta', 'Crèmerie et fromages', 'g', 12, 200, 'bloc de 200 g', false, false, null, null, null, null, 270, 16, 1, 22, 0, null, 'fromage'),
  ('cheddar', 'Cheddar', 'Crèmerie et fromages', 'g', 15, 200, 'bloc de 200 g', false, false, null, null, null, null, 400, 25, 0.5, 33, 0, null, 'fromage'),
  ('tofu', 'Tofu nature ferme', 'Crèmerie et fromages', 'g', 8, 400, 'paquet de 2 × 200 g', false, false, null, null, null, null, 130, 13, 1.5, 8, 1, null, 'soja'),
  ('tempeh', 'Tempeh', 'Crèmerie et fromages', 'g', 25, 200, 'paquet de 200 g', false, false, null, null, null, null, 190, 19, 9, 10.8, 5, null, 'soja'),
  ('tortilla', 'Tortillas de blé', 'Épicerie salée', 'piece', 0.3, 8, 'paquet de 8', false, false, 'Tortillas de blé', 'tortilla', 'tortillas', null, 300, 8, 50, 7, 3, 40, 'feculent'),
  ('pain-pita', 'Pains pita', 'Épicerie salée', 'piece', 0.35, 6, 'paquet de 6', false, false, null, 'pain', 'pains', null, 270, 9, 55, 1.2, 2.5, 70, 'feculent'),
  ('pain-campagne', 'Pain de campagne', 'Épicerie salée', 'g', 5, 500, 'boule de 500 g', false, false, null, null, null, null, 250, 9, 48, 1.5, 4, null, 'feculent'),
  ('galette-sarrasin', 'Galettes de sarrasin', 'Crèmerie et fromages', 'piece', 0.4, 6, 'paquet de 6', false, false, null, 'galette', 'galettes', null, 200, 6, 40, 1.5, 4, 50, 'cereale-complete'),
  ('pates-completes', 'Pâtes complètes', 'Épicerie salée', 'g', 2.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 350, 13, 64, 2.5, 8, null, 'cereale-complete'),
  ('coquillettes', 'Coquillettes', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12.5, 71, 1.5, 3, null, 'feculent'),
  ('nouilles', 'Nouilles chinoises aux œufs', 'Épicerie salée', 'g', 5, 250, 'paquet de 250 g', false, false, null, null, null, null, 370, 13, 70, 3, 3, null, 'feculent'),
  ('nouilles-riz', 'Nouilles de riz', 'Épicerie salée', 'g', 6, 400, 'paquet de 400 g', false, false, null, null, null, null, 360, 6, 82, 0.6, 1.5, null, 'feculent'),
  ('soba', 'Nouilles soba (sarrasin)', 'Épicerie salée', 'g', 10, 300, 'paquet de 300 g', false, false, null, null, null, null, 340, 13, 68, 2, 4, null, 'cereale-complete'),
  ('gnocchi', 'Gnocchis', 'Épicerie salée', 'g', 4, 500, 'paquet de 500 g', false, false, null, null, null, null, 150, 3.5, 32, 0.5, 2, null, 'feculent'),
  ('riz', 'Riz basmati', 'Épicerie salée', 'g', 3, 1000, 'paquet de 1 kg', false, false, null, null, null, null, 355, 8, 78, 1, 1.3, null, 'feculent'),
  ('semoule-complete', 'Semoule complète', 'Épicerie salée', 'g', 3.2, 500, 'paquet de 500 g', false, false, null, null, null, null, 345, 12.5, 62, 2.2, 9, null, 'cereale-complete'),
  ('boulgour', 'Boulgour', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null, 350, 12, 70, 1.7, 8, null, 'cereale-complete'),
  ('sarrasin', 'Sarrasin décortiqué (kasha)', 'Épicerie salée', 'g', 6, 500, 'paquet de 500 g', false, false, null, null, null, null, 345, 13, 68, 3.4, 10, null, 'cereale-complete'),
  ('lentilles-corail', 'Lentilles corail', 'Épicerie salée', 'g', 4.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 340, 25, 50, 2, 11, null, 'legumineuse'),
  ('lentilles-boite', 'Lentilles cuites', 'Conserves et bocaux', 'piece', 1.3, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 115, 8.5, 15, 0.6, 7.5, 265, 'legumineuse'),
  ('pois-chiches', 'Pois chiches', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 140, 8, 18, 2.6, 6.5, 265, 'legumineuse'),
  ('haricots-rouges', 'Haricots rouges', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 110, 8, 14, 0.5, 7, 250, 'legumineuse'),
  ('haricots-blancs', 'Haricots blancs', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 105, 7, 14, 0.5, 7, 250, 'legumineuse'),
  ('haricots-noirs', 'Haricots noirs', 'Conserves et bocaux', 'piece', 1.3, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 130, 8.5, 17, 0.5, 7, 250, 'legumineuse'),
  ('flageolets', 'Flageolets', 'Conserves et bocaux', 'piece', 1.2, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 100, 7, 13, 0.7, 6, 265, 'legumineuse'),
  ('mais', 'Maïs doux', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 285 g', false, false, null, 'boîte', 'boîtes', null, 95, 3, 16, 1.5, 3, 285, 'feculent'),
  ('tomates-concassees', 'Tomates concassées', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g', false, false, null, 'boîte', 'boîtes', null, 25, 1.2, 3.5, 0.3, 1.3, 400, 'legume'),
  ('tomates-sechees', 'Tomates séchées à l’huile', 'Conserves et bocaux', 'g', 22, 180, 'bocal (180 g égouttés)', false, false, null, null, null, null, 210, 5, 14, 14, 5, null, 'legume'),
  ('lait-coco', 'Lait de coco', 'Conserves et bocaux', 'ml', 4, 400, 'boîte de 40 cl', false, false, null, null, null, null, 180, 2, 3, 18, 0, null, 'matiere-grasse'),
  ('pesto', 'Pesto au basilic', 'Conserves et bocaux', 'g', 13, 190, 'pot de 190 g', false, false, null, null, null, null, 450, 5, 5, 45, 1.5, null, 'matiere-grasse'),
  ('beurre-cacahuete', 'Beurre de cacahuète', 'Épicerie salée', 'g', 9, 350, 'pot de 350 g', false, false, null, null, null, null, 600, 25, 14, 50, 6, null, 'oleagineux'),
  ('tahini', 'Tahini (purée de sésame)', 'Épicerie salée', 'g', 16, 250, 'pot de 250 g', false, false, null, null, null, 5, 600, 18, 10, 55, 9, null, 'oleagineux'),
  ('cacahuetes', 'Cacahuètes grillées non salées', 'Épicerie salée', 'g', 8, 200, 'sachet de 200 g', false, false, null, null, null, null, 590, 26, 12, 49, 8, null, 'oleagineux'),
  ('noix-cajou', 'Noix de cajou', 'Épicerie salée', 'g', 20, 200, 'sachet de 200 g', false, false, null, null, null, null, 590, 18, 27, 46, 3, null, 'oleagineux'),
  ('noix', 'Cerneaux de noix', 'Épicerie salée', 'g', 22, 150, 'sachet de 150 g', false, false, null, null, null, null, 700, 15, 7, 65, 6, null, 'oleagineux'),
  ('graines-sesame', 'Graines de sésame', 'Épicerie salée', 'g', 12, 100, 'sachet de 100 g', false, false, null, null, null, 3, 600, 18, 12, 50, 12, null, 'oleagineux'),
  ('raisins-secs', 'Raisins secs', 'Épicerie salée', 'g', 8, 250, 'sachet de 250 g', false, false, null, null, null, null, 300, 3, 68, 0.5, 4, null, 'fruit'),
  ('huile-olive', 'Huile d’olive', 'Épices et condiments', 'ml', 9.5, 1000, 'bouteille de 1 L', true, false, null, null, null, null, 820, 0, 0, 91, 0, null, 'matiere-grasse'),
  ('huile-neutre', 'Huile de tournesol', 'Épices et condiments', 'ml', 2.5, 1000, 'bouteille de 1 L', true, false, null, null, null, null, 820, 0, 0, 91, 0, null, 'matiere-grasse'),
  ('huile-sesame', 'Huile de sésame', 'Épices et condiments', 'ml', 16, 250, 'bouteille de 25 cl', true, false, null, null, null, null, 820, 0, 0, 91, 0, null, 'matiere-grasse'),
  ('sel', 'Sel', 'Épices et condiments', 'g', 0.6, 1000, 'paquet de 1 kg', true, true, null, null, null, null, 0, 0, 0, 0, 0, null, 'condiment'),
  ('poivre', 'Poivre noir moulu', 'Épices et condiments', 'g', 30, 50, 'pot de 50 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('cumin', 'Cumin moulu', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('curry', 'Curry en poudre', 'Épices et condiments', 'g', 25, 50, 'pot de 50 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('curcuma', 'Curcuma', 'Épices et condiments', 'g', 28, 40, 'pot de 40 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('garam-masala', 'Garam masala', 'Épices et condiments', 'g', 35, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('ras-el-hanout', 'Ras el hanout', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('paprika', 'Paprika', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('paprika-fume', 'Paprika fumé', 'Épices et condiments', 'g', 40, 40, 'pot de 40 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('coriandre-moulue', 'Coriandre moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('cannelle', 'Cannelle moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('piment', 'Piment en flocons', 'Épices et condiments', 'g', 35, 30, 'pot de 30 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('herbes-provence', 'Herbes de Provence', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('thym', 'Thym séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('origan', 'Origan séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('romarin', 'Romarin séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('badiane', 'Badiane (anis étoilé)', 'Épices et condiments', 'piece', 0.15, 20, 'sachet', true, true, null, 'étoile', 'étoiles', null, 0, 0, 0, 0, 0, 1, 'epice'),
  ('bouillon', 'Bouillon cube (sans lactose)', 'Épices et condiments', 'piece', 0.18, 12, 'boîte de 12', true, false, null, 'cube', 'cubes', null, 250, 10, 25, 12, 0, 10, 'condiment'),
  ('sauce-soja', 'Sauce soja', 'Épices et condiments', 'ml', 7, 500, 'bouteille de 50 cl', true, true, null, null, null, null, 60, 8, 6, 0, 0, null, 'condiment'),
  ('sauce-poisson', 'Sauce poisson (nuoc-mâm)', 'Épices et condiments', 'ml', 8, 200, 'bouteille de 20 cl', true, true, null, null, null, null, 35, 5, 3, 0, 0, null, 'condiment'),
  ('sauce-hoisin', 'Sauce hoisin', 'Épices et condiments', 'g', 14, 250, 'bouteille de 250 g', true, false, null, null, null, 6, 220, 3, 44, 3, 2, null, 'condiment'),
  ('harissa', 'Harissa', 'Épices et condiments', 'g', 18, 135, 'tube de 135 g', true, true, null, null, null, 5, 80, 3, 8, 3.5, 5, null, 'condiment'),
  ('pate-curry-rouge', 'Pâte de curry rouge', 'Épices et condiments', 'g', 25, 114, 'pot de 114 g', true, false, null, null, null, 5, 120, 3, 12, 6, 5, null, 'condiment'),
  ('pate-curry-vert', 'Pâte de curry vert', 'Épices et condiments', 'g', 25, 114, 'pot de 114 g', true, false, null, null, null, 5, 120, 3, 12, 6, 5, null, 'condiment'),
  ('vinaigre', 'Vinaigre de vin', 'Épices et condiments', 'ml', 3, 500, 'bouteille de 50 cl', true, false, null, null, null, null, 20, 0, 0.5, 0, 0, null, 'condiment'),
  ('vinaigre-riz', 'Vinaigre de riz', 'Épices et condiments', 'ml', 8, 250, 'bouteille de 25 cl', true, false, null, null, null, null, 20, 0, 4, 0, 0, null, 'condiment'),
  ('vinaigre-balsamique', 'Vinaigre balsamique', 'Épices et condiments', 'ml', 8, 250, 'bouteille de 25 cl', true, false, null, null, null, null, 100, 0.5, 20, 0, 0, null, 'condiment'),
  ('moutarde', 'Moutarde de Dijon', 'Épices et condiments', 'g', 5, 370, 'pot de 370 g', true, false, null, null, null, 5, 150, 7, 5, 11, 3, null, 'condiment'),
  ('moutarde-ancienne', 'Moutarde à l’ancienne', 'Épices et condiments', 'g', 7, 210, 'pot de 210 g', true, false, null, null, null, 5, 150, 7, 6, 10, 4, null, 'condiment'),
  ('miel', 'Miel', 'Épices et condiments', 'g', 12, 500, 'pot de 500 g', true, false, null, null, null, 7, 320, 0.4, 80, 0, 0, null, 'sucre'),
  ('sirop-erable', 'Sirop d’érable', 'Épices et condiments', 'g', 25, 250, 'bouteille de 250 g', true, false, null, null, null, 6, 260, 0, 67, 0, 0, null, 'sucre'),
  ('sucre', 'Sucre en poudre', 'Épices et condiments', 'g', 1.3, 1000, 'paquet de 1 kg', true, false, null, null, null, 4, 400, 0, 100, 0, 0, null, 'sucre'),
  ('maizena', 'Fécule de maïs (Maïzena)', 'Épices et condiments', 'g', 6, 400, 'boîte de 400 g', true, false, null, null, null, 3, 350, 0.3, 87, 0.1, 0.5, null, 'feculent'),
  ('orange', 'Orange', 'Fruits et légumes', 'piece', 0.45, 1, 'pièce', false, false, 'Oranges', null, null, null, 45, 0.9, 9, 0.2, 2, 150, 'fruit')
on conflict (id) do nothing;

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-poele-lentilles-tiedes-a-la-moutarde-et-epinards', 'recette', 'Saumon poêlé, lentilles tièdes à la moutarde et épinards', 'poisson', 'poelee', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Sortir le saumon du réfrigérateur 10 min avant la cuisson (s’il est surgelé, le faire décongeler la veille au réfrigérateur). Rincer et égoutter les lentilles.","Vinaigrette : mélanger la moutarde à l’ancienne, le vinaigre, 2 cs d’huile, le sel et le poivre. Y ajouter les échalotes finement ciselées.","Râper les carottes. Dans une casserole, réchauffer les lentilles 3 min à feu doux avec 2 cs d’eau, puis les mélanger avec la vinaigrette et les carottes râpées.","Chauffer le reste d’huile dans une poêle. Saisir les pavés côté peau 5 min à feu moyen-vif sans les bouger : la peau devient croustillante. Les retourner et cuire 2 à 3 min (le centre reste légèrement rosé).","Retirer le saumon, puis faire tomber les épinards 1 min dans la même poêle avec une pincée de sel.","Servir les lentilles tièdes avec les épinards et le saumon émietté en gros morceaux, parsemer de persil."]'::jsonb, 'Les lentilles en boîte, déjà cuites, permettent un plat de légumineuses en 25 min. Pour la boîte à lunch, émietter le saumon dans les lentilles : c’est aussi bon froid que réchauffé.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'lentilles-boite', 2::numeric, null, null),
  (2, 'epinards-frais', 300::numeric, null, null),
  (3, 'carotte', 250::numeric, null, null),
  (4, 'echalote', 2::numeric, null, null),
  (5, 'moutarde-ancienne', 1::numeric, 'cs', null),
  (6, 'vinaigre', 2::numeric, 'cs', null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'sel', 0.5::numeric, 'cc', null),
  (10, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-poele-lentilles-tiedes-a-la-moutarde-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('truite-poelee-taboule-de-boulgour-aux-herbes', 'recette', 'Truite poêlée, taboulé de boulgour aux herbes', 'poisson', 'poelee', 'boulgour', array['printemps', 'ete']::text[], 4, 15, 12, null, true, true, null, array[]::text[], '["Verser le boulgour dans un saladier avec 1/2 cc de sel. Couvrir d’eau bouillante (1,5 fois son volume), poser une assiette dessus et laisser gonfler 10 min.","Pendant ce temps, couper le concombre et les tomates en petits dés, émincer finement l’oignon rouge, hacher la menthe et le persil.","Égrainer le boulgour à la fourchette, ajouter les légumes, les herbes, le jus d’un citron et demi, 3 cs d’huile et le poivre. Mélanger.","Éponger les pavés de truite. Chauffer le reste d’huile dans une poêle et les cuire côté peau 4 min à feu moyen-vif, puis 2 min de l’autre côté. Saler.","Servir la truite sur le taboulé avec le demi-citron restant en quartiers."]'::jsonb, 'La truite est un poisson gras (oméga-3), moins chère que le saumon. Le taboulé est meilleur après 1 h au frais : en préparer la veille pour les boîtes à lunch.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'truite', 500::numeric, null, null),
  (1, 'boulgour', 240::numeric, null, null),
  (2, 'concombre', 1::numeric, null, null),
  (3, 'tomate', 400::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'menthe', 1::numeric, null, null),
  (6, 'persil', 1::numeric, null, null),
  (7, 'citron', 2::numeric, null, null),
  (8, 'huile-olive', 4::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'truite-poelee-taboule-de-boulgour-aux-herbes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('filets-de-maquereau-grilles-salade-tiede-de-pois-chiches-au-cumin', 'recette', 'Filets de maquereau grillés, salade tiède de pois chiches au cumin', 'poisson', 'grillade', 'légumineuses', array['printemps', 'ete']::text[], 4, 15, 10, null, true, true, null, array[]::text[], '["Rincer et égoutter les pois chiches. Émincer l’oignon rouge, couper les tomates cerises en deux.","Chauffer 1 cs d’huile dans une poêle, ajouter les pois chiches et le cumin, faire dorer 5 min en remuant. Saler.","Hors du feu, ajouter l’oignon, les tomates, le jus du citron, 1 cs d’huile et la coriandre hachée.","Badigeonner les filets de maquereau du reste d’huile, les saupoudrer de paprika. Les cuire 3 min côté peau dans une poêle bien chaude, puis 1 min de l’autre côté.","Réchauffer les pains pita 1 min dans la poêle. Servir la salade de pois chiches sur la roquette, avec le maquereau et les pitas."]'::jsonb, 'Le maquereau frais cuit en 4 min. Retirer les arêtes centrales avec une pince à épiler ou en incisant de part et d’autre. En boîte à lunch, mettre la roquette à part.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'maquereau', 500::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'tomate-cerise', 250::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'roquette', 100::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'coriandre', 1::numeric, null, null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'paprika', 0.5::numeric, 'cc', null),
  (9, 'pain-pita', 4::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'filets-de-maquereau-grilles-salade-tiede-de-pois-chiches-au-cumin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('couscous-express-aux-sardines-pois-chiches-et-legumes', 'recette', 'Couscous express aux sardines, pois chiches et légumes', 'poisson', 'couscous', 'semoule', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Éplucher les carottes et les couper en rondelles fines (elles cuiront plus vite). Couper les courgettes en dés, émincer l’oignon.","Dans une sauteuse, faire revenir l’oignon 3 min dans l’huile. Ajouter les carottes et le ras-el-hanout, remuer 1 min.","Ajouter les tomates concassées, la harissa, le bouillon émietté et 20 cl d’eau. Couvrir et cuire 8 min, puis ajouter les courgettes et les pois chiches rincés et cuire encore 7 min.","Pendant ce temps, verser la semoule dans un saladier avec le sel, couvrir de 25 cl d’eau bouillante et laisser gonfler 5 min à couvert. Égrainer à la fourchette.","Égoutter les sardines, les poser sur les légumes et laisser chauffer 2 min sans remuer.","Servir la semoule avec les légumes, les sardines, la coriandre et des quartiers de citron."]'::jsonb, 'Les sardines en boîte apportent oméga-3 et calcium (avec les arêtes, très tendres). Ajuster la harissa selon les goûts : 1 cc pique peu.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'sardines-boite', 3::numeric, null, null),
  (1, 'semoule-complete', 240::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'courgette', 400::numeric, null, null),
  (4, 'carotte', 300::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'tomates-concassees', 1::numeric, null, null),
  (7, 'ras-el-hanout', 2::numeric, 'cc', null),
  (8, 'harissa', 1::numeric, 'cc', null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'citron', 1::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'couscous-express-aux-sardines-pois-chiches-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-laque-soja-miel-riz-brocoli-et-edamame', 'recette', 'Saumon laqué soja-miel, riz, brocoli et edamame', 'poisson', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Rincer le riz et le cuire 12 min dans 1,5 fois son volume d’eau salée, à couvert et à feu doux.","Mélanger la sauce soja, le miel, le gingembre râpé et l’ail râpé.","Couper le brocoli en petits bouquets. Les cuire 4 min à la vapeur ou à l’eau bouillante avec les edamame, puis égoutter.","Couper le saumon en gros cubes. Les saisir 2 min dans l’huile à feu vif, verser la sauce et laisser réduire 2 à 3 min en enrobant les morceaux : la sauce devient sirupeuse.","Servir le riz avec le brocoli, les edamame et le saumon laqué. Parsemer de sésame et d’oignon nouveau émincé."]'::jsonb, 'Les edamame (fèves de soja) se trouvent au rayon surgelés : ils ajoutent fibres et protéines. Le miel caramélise vite : baisser le feu dès que la sauce épaissit.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'saumon', 500::numeric, null, null),
  (1, 'riz', 240::numeric, null, null),
  (2, 'brocoli', 500::numeric, null, null),
  (3, 'edamame', 250::numeric, null, null),
  (4, 'sauce-soja', 4::numeric, 'cs', null),
  (5, 'miel', 1::numeric, 'cs', null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'graines-sesame', 1::numeric, 'cs', null),
  (9, 'oignon-nouveau', 2::numeric, null, null),
  (10, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'saumon-laque-soja-miel-riz-brocoli-et-edamame' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cabillaud-poele-ecrase-de-haricots-blancs-a-l-ail-et-haricots-verts', 'recette', 'Cabillaud poêlé, écrasé de haricots blancs à l’ail et haricots verts', 'poisson', 'poelee', 'haricots', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Faire décongeler le cabillaud (la veille au réfrigérateur, ou 10 min dans un sac sous l’eau froide). L’éponger soigneusement.","Cuire les haricots verts 8 min à l’eau bouillante salée, les égoutter.","Dans une casserole, faire chauffer doucement 2 cs d’huile avec l’ail émincé et le romarin 2 min, sans colorer. Ajouter les haricots blancs rincés et 5 cl d’eau, chauffer 4 min puis écraser grossièrement à la fourchette. Saler, poivrer, ajouter le zeste du citron.","Saler le cabillaud. Le cuire 3 à 4 min de chaque côté dans le reste d’huile à feu moyen : la chair se détache en lamelles nacrées.","Servir le poisson sur l’écrasé, avec les haricots verts, un filet de jus de citron et le persil haché. Accompagner de pain grillé."]'::jsonb, 'L’écrasé de haricots blancs remplace la purée : plus de fibres, plus de protéines, et prêt en 5 min.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 600::numeric, null, null),
  (1, 'haricots-blancs', 2::numeric, null, null),
  (2, 'haricots-verts', 400::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'romarin', 0.5::numeric, 'cc', null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'pain-campagne', 200::numeric, null, null),
  (8, 'huile-olive', 4::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null),
  (10, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-poele-ecrase-de-haricots-blancs-a-l-ail-et-haricots-verts' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-express-de-lieu-noir-aux-lentilles-corail-et-epinards', 'recette', 'Curry express de lieu noir aux lentilles corail et épinards', 'poisson', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz. Rincer les lentilles corail dans une passoire jusqu’à ce que l’eau soit claire.","Faire revenir l’oignon émincé et le gingembre râpé 3 min dans l’huile. Ajouter la pâte de curry et remuer 1 min.","Ajouter les lentilles, les tomates, le lait de coco, les épinards surgelés et 30 cl d’eau. Cuire 12 min à petits bouillons en remuant de temps en temps : les lentilles se défont.","Couper le lieu noir en gros morceaux, les déposer dans la sauce, couvrir et cuire 5 min à feu doux sans remuer pour ne pas les casser.","Saler, ajouter le jus du citron vert et la coriandre. Servir avec le riz."]'::jsonb, 'Le lieu noir peut cuire directement surgelé : compter alors 8 min. Se garde 3 jours au réfrigérateur et se réchauffe très bien.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lieu-noir', 500::numeric, null, null),
  (1, 'lentilles-corail', 150::numeric, null, null),
  (2, 'epinards-surgeles', 400::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'lait-coco', 200::numeric, null, null),
  (5, 'pate-curry-rouge', 1::numeric, 'cs', null),
  (6, 'oignon', 1::numeric, null, null),
  (7, 'gingembre', 10::numeric, null, null),
  (8, 'riz', 220::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'citron-vert', 1::numeric, null, null),
  (11, 'huile-neutre', 1::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-express-de-lieu-noir-aux-lentilles-corail-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-mexicain-aux-crevettes-haricots-noirs-et-mais', 'recette', 'Bol mexicain aux crevettes, haricots noirs et maïs', 'poisson', 'bol', 'riz', array['printemps', 'ete']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire le riz. Faire décongeler les crevettes dans une passoire sous l’eau froide, les éponger.","Salsa : couper les tomates en dés, émincer la moitié de l’oignon rouge, mélanger avec la moitié de la coriandre, le jus d’un citron vert et une pincée de sel.","Faire revenir le reste de l’oignon et l’ail 3 min dans 1 cs d’huile. Ajouter les haricots noirs rincés, le maïs égoutté, le cumin et 5 cl d’eau, chauffer 5 min.","Mélanger les crevettes avec le paprika fumé. Les saisir 2 min de chaque côté dans le reste d’huile : elles deviennent roses et opaques.","Composer les bols : riz, haricots et maïs, crevettes, salsa, avocat en tranches. Finir avec la coriandre et des quartiers de citron vert."]'::jsonb, 'Pour la boîte à lunch, couper l’avocat au dernier moment et l’arroser de citron vert pour qu’il ne noircisse pas.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 400::numeric, null, null),
  (1, 'haricots-noirs', 2::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'tomate', 300::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'avocat', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'citron-vert', 2::numeric, null, null),
  (8, 'coriandre', 1::numeric, null, null),
  (9, 'cumin', 1::numeric, 'cc', null),
  (10, 'paprika-fume', 1::numeric, 'cc', null),
  (11, 'riz', 220::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-mexicain-aux-crevettes-haricots-noirs-et-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-riz-au-maquereau-chou-rouge-edamame-et-avocat', 'recette', 'Bol de riz au maquereau, chou rouge, edamame et avocat', 'poisson', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 12, null, true, false, null, array[]::text[], '["Cuire le riz, puis l’étaler dans une assiette pour qu’il tiédisse. Cuire les edamame 4 min à l’eau bouillante et les refroidir sous l’eau froide.","Sauce : mélanger la sauce soja, le vinaigre de riz, l’huile de sésame et le gingembre râpé.","Émincer très finement le chou rouge, râper les carottes, couper le concombre en demi-rondelles et les avocats en tranches.","Égoutter le maquereau et le détailler en gros morceaux.","Composer les bols : riz, crudités, edamame, maquereau et avocat. Arroser de sauce et parsemer de sésame."]'::jsonb, 'Un bol de placard : maquereau en boîte et edamame surgelés. Le chou rouge émincé se garde 3 jours au frais, prêt pour les bols suivants.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'maquereau-boite', 3::numeric, null, null),
  (1, 'riz', 240::numeric, null, null),
  (2, 'edamame', 200::numeric, null, null),
  (3, 'chou-rouge', 0.25::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'concombre', 1::numeric, null, null),
  (6, 'avocat', 2::numeric, null, null),
  (7, 'sauce-soja', 3::numeric, 'cs', null),
  (8, 'vinaigre-riz', 2::numeric, 'cs', null),
  (9, 'gingembre', 10::numeric, null, null),
  (10, 'graines-sesame', 1::numeric, 'cs', null),
  (11, 'huile-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-riz-au-maquereau-chou-rouge-edamame-et-avocat' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-repas-de-poisson-au-fenouil-et-pommes-de-terre', 'recette', 'Soupe-repas de poisson au fenouil et pommes de terre', 'poisson', 'soupe', 'pommes de terre', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Émincer le fenouil et le poireau (bien rincer le poireau entre les feuilles). Éplucher les pommes de terre et les couper en dés de 1,5 cm.","Dans un faitout, faire revenir le fenouil, le poireau et l’ail 4 min dans l’huile.","Ajouter les pommes de terre, les tomates, le paprika, les herbes, le bouillon et 1,2 L d’eau. Porter à ébullition et cuire 12 min.","Couper le merlu en gros cubes, les ajouter et cuire 4 min à frémissement, sans faire bouillir fort.","Goûter, saler si besoin, parsemer de persil. Servir avec le pain grillé."]'::jsonb, 'Une soupe complète : poisson, légumes et pommes de terre dans le même bol. Se réchauffe doucement, sans bouillir, pour que le poisson reste moelleux.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'merlu', 500::numeric, null, null),
  (1, 'pomme-de-terre', 800::numeric, null, null),
  (2, 'fenouil', 1::numeric, null, null),
  (3, 'poireau', 1::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'bouillon', 2::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'herbes-provence', 1::numeric, 'cc', null),
  (9, 'persil', 0.5::numeric, null, null),
  (10, 'pain-campagne', 300::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-repas-de-poisson-au-fenouil-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('papillotes-de-truite-au-fenouil-et-a-l-orange-boulgour', 'recette', 'Papillotes de truite au fenouil et à l’orange, boulgour', 'poisson', 'papillote', 'boulgour', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Émincer très finement les fenouils (à la mandoline si possible), couper l’orange en fines rondelles.","Préparer 4 grandes feuilles de papier cuisson. Déposer sur chacune un lit de fenouil, un pavé de truite, des rondelles d’orange, de l’aneth, 1/2 cs d’huile, du sel et du poivre. Fermer en papillote en repliant bien les bords.","Enfourner 15 à 18 min.","Pendant ce temps, cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, ajouter les petits pois surgelés les 4 dernières minutes. Assaisonner avec le jus du citron et le reste d’huile.","Servir les papillotes ouvertes à table avec le boulgour."]'::jsonb, 'Le fenouil émincé finement cuit en même temps que le poisson. Pour la boîte à lunch, verser le jus de la papillote sur le boulgour.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'truite', 500::numeric, null, null),
  (1, 'fenouil', 2::numeric, null, null),
  (2, 'orange', 1::numeric, null, null),
  (3, 'boulgour', 240::numeric, null, null),
  (4, 'aneth', 0.5::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'petits-pois', 200::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'papillotes-de-truite-au-fenouil-et-a-l-orange-boulgour' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('nouilles-soba-au-saumon-edamame-et-brocoli', 'recette', 'Nouilles soba au saumon, edamame et brocoli', 'poisson', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les soba 4 à 5 min à l’eau bouillante (voir le paquet), les rincer à l’eau froide pour retirer l’amidon et les égoutter.","Couper le brocoli en petits bouquets et le saumon en cubes. Émincer les oignons nouveaux, râper le gingembre et l’ail.","Saisir le saumon 2 min dans l’huile neutre à feu vif, réserver.","Dans le même wok, faire sauter le brocoli et les edamame 4 min avec 3 cs d’eau. Ajouter le gingembre, l’ail et le blanc des oignons, 1 min.","Ajouter les nouilles, la sauce soja, l’huile de sésame et le jus du citron vert, mélanger 1 min. Remettre le saumon délicatement et parsemer du vert des oignons."]'::jsonb, 'Les soba (nouilles de sarrasin) apportent plus de fibres que les nouilles de blé. Rincées à l’eau froide, elles ne collent pas, même le lendemain.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'soba', 250::numeric, null, null),
  (1, 'saumon', 400::numeric, null, null),
  (2, 'edamame', 150::numeric, null, null),
  (3, 'brocoli', 400::numeric, null, null),
  (4, 'oignon-nouveau', 3::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'sauce-soja', 4::numeric, 'cs', null),
  (8, 'citron-vert', 1::numeric, null, null),
  (9, 'huile-sesame', 1::numeric, 'cs', null),
  (10, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'nouilles-soba-au-saumon-edamame-et-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-lentilles-au-thon-carottes-et-pomme', 'recette', 'Salade de lentilles au thon, carottes et pomme', 'poisson', 'salade', 'lentilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 0, null, true, false, null, array[]::text[], '["Rincer et égoutter les lentilles.","Vinaigrette au fond du saladier : moutarde, vinaigre, huile, sel et poivre, puis l’échalote finement ciselée.","Râper les carottes, couper la pomme en petits dés (sans l’éplucher) et l’ajouter tout de suite à la vinaigrette pour qu’elle ne noircisse pas.","Ajouter les lentilles, le thon égoutté émietté et le persil haché. Mélanger.","Concasser les noix et les parsemer au moment de servir. Servir avec le pain."]'::jsonb, 'Zéro cuisson. La salade gagne en goût après 1 h au frais : idéale pour la boîte à lunch du lendemain.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-boite', 2::numeric, null, null),
  (1, 'thon-boite', 2::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'pomme', 1::numeric, null, null),
  (4, 'echalote', 1::numeric, null, null),
  (5, 'persil', 1::numeric, null, null),
  (6, 'noix', 40::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cs', null),
  (8, 'vinaigre', 2::numeric, 'cs', null),
  (9, 'pain-campagne', 250::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-lentilles-au-thon-carottes-et-pomme' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-vert-de-crevettes-courgettes-et-nouilles-de-riz', 'recette', 'Curry vert de crevettes, courgettes et nouilles de riz', 'poisson', 'curry', 'nouilles', array['printemps', 'ete']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Faire tremper les nouilles de riz dans l’eau bouillante 5 min (voir le paquet), les égoutter.","Couper les courgettes en demi-rondelles, les haricots verts en deux, émincer l’oignon.","Faire revenir l’oignon 2 min dans l’huile, ajouter la pâte de curry vert et remuer 1 min pour libérer les arômes.","Verser le lait de coco et 10 cl d’eau, ajouter les haricots verts et cuire 4 min, puis les courgettes 3 min.","Ajouter les crevettes et cuire 3 min : elles deviennent roses. Assaisonner avec la sauce poisson et le jus du citron vert.","Servir sur les nouilles avec le basilic."]'::jsonb, 'La pâte de curry vert varie beaucoup en force selon les marques : commencer par 1 cs et goûter.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 400::numeric, null, null),
  (1, 'nouilles-riz', 250::numeric, null, null),
  (2, 'courgette', 400::numeric, null, null),
  (3, 'haricots-verts', 250::numeric, null, null),
  (4, 'lait-coco', 250::numeric, null, null),
  (5, 'pate-curry-vert', 1::numeric, 'cs', null),
  (6, 'sauce-poisson', 1::numeric, 'cs', null),
  (7, 'citron-vert', 1::numeric, null, null),
  (8, 'basilic', 0.5::numeric, null, null),
  (9, 'oignon', 1::numeric, null, null),
  (10, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-vert-de-crevettes-courgettes-et-nouilles-de-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('merlu-a-la-tomate-et-aux-pois-chiches-a-l-espagnole', 'recette', 'Merlu à la tomate et aux pois chiches, à l’espagnole', 'poisson', 'mijote', 'légumineuses', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Émincer l’oignon et l’ail. Les faire revenir 4 min dans l’huile dans une sauteuse.","Ajouter le paprika fumé et le cumin, remuer 30 s, puis les tomates, les pois chiches rincés et 10 cl d’eau. Laisser mijoter 8 min.","Ajouter les épinards par poignées en remuant : ils fondent en 2 min.","Saler le merlu, le poser sur la sauce, couvrir et cuire 5 à 6 min à feu doux.","Parsemer de persil et servir avec le pain grillé pour saucer."]'::jsonb, 'Inspiré des « garbanzos con espinacas » andalous. Le cabillaud ou le lieu noir conviennent aussi.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'merlu', 500::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'epinards-frais', 300::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 3::numeric, null, null),
  (6, 'paprika-fume', 1::numeric, 'cc', null),
  (7, 'cumin', 0.5::numeric, 'cc', null),
  (8, 'persil', 0.5::numeric, null, null),
  (9, 'pain-campagne', 200::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'merlu-a-la-tomate-et-aux-pois-chiches-a-l-espagnole' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('galettes-de-sarrasin-au-saumon-fume-epinards-et-oeuf', 'recette', 'Galettes de sarrasin au saumon fumé, épinards et œuf', 'poisson', 'galettes', 'sarrasin', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Faire dorer les champignons émincés 5 min dans une poêle avec l’huile, ajouter les épinards et les faire tomber 2 min. Poivrer, puis égoutter en pressant pour retirer l’eau.","Chauffer une grande poêle à feu moyen. Poser une galette, parsemer d’un peu d’emmental, ajouter des épinards aux champignons et des lanières de saumon fumé.","Pour 4 des galettes, casser un œuf au centre, couvrir 3 min : le blanc prend, le jaune reste coulant.","Replier les bords de chaque galette en carré et laisser dorer encore 1 min.","Servir avec la ciboulette ciselée et un filet de citron. Compter 2 galettes par personne."]'::jsonb, 'Le saumon fumé est déjà salé : ne pas saler. Pour emporter, plier les galettes en quatre sans œuf et les réchauffer à la poêle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'galette-sarrasin', 8::numeric, null, null),
  (1, 'saumon-fume', 200::numeric, null, null),
  (2, 'epinards-frais', 400::numeric, null, null),
  (3, 'champignon', 250::numeric, null, null),
  (4, 'oeuf', 4::numeric, null, null),
  (5, 'emmental', 80::numeric, null, null),
  (6, 'ciboulette', 0.5::numeric, null, null),
  (7, 'citron', 1::numeric, null, null),
  (8, 'huile-olive', 1::numeric, 'cs', null),
  (9, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'galettes-de-sarrasin-au-saumon-fume-epinards-et-oeuf' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dahl-express-de-lentilles-corail-aux-epinards-et-lait-de-coco', 'recette', 'Dahl express de lentilles corail aux épinards et lait de coco', 'vegetarien', 'dahl', 'riz', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz. Rincer les lentilles corail jusqu’à ce que l’eau soit claire.","Faire revenir l’oignon émincé 3 min dans l’huile, ajouter l’ail et le gingembre râpés, puis le curry, le cumin et le curcuma. Remuer 1 min.","Ajouter les lentilles, les tomates, les épinards surgelés et 50 cl d’eau. Cuire 15 min à feu moyen en remuant souvent : les lentilles se défont et le dahl épaissit.","Verser le lait de coco, saler et chauffer 2 min. Ajouter un peu d’eau si le dahl est trop épais.","Servir avec le riz, la coriandre et un filet de citron."]'::jsonb, 'Le dahl épaissit en refroidissant : au réchauffage, détendre avec un peu d’eau. Se congèle très bien en portions.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-corail', 300::numeric, null, null),
  (1, 'epinards-surgeles', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'lait-coco', 200::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'gingembre', 15::numeric, null, null),
  (7, 'curry', 2::numeric, 'cc', null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'curcuma', 1::numeric, 'cc', null),
  (10, 'riz', 200::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'citron', 1::numeric, null, null),
  (13, 'huile-neutre', 1::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dahl-express-de-lentilles-corail-aux-epinards-et-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chili-sin-carne-express-aux-haricots-rouges-et-mais', 'recette', 'Chili sin carne express aux haricots rouges et maïs', 'vegetarien', 'chili', 'riz', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz. Râper les carottes, émincer l’oignon et l’ail.","Faire revenir l’oignon et les carottes 4 min dans l’huile. Ajouter l’ail, le cumin, le paprika fumé et le piment, remuer 1 min.","Ajouter les haricots rouges et noirs rincés, le maïs égoutté, les tomates et 10 cl d’eau. Laisser mijoter 12 min.","Écraser une louche de haricots contre la paroi pour épaissir la sauce. Saler, ajouter le jus du citron vert.","Servir avec le riz, le cheddar râpé et la coriandre."]'::jsonb, 'Les carottes râpées remplacent la viande hachée en texture et adoucissent la sauce. Encore meilleur le lendemain.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-rouges', 2::numeric, null, null),
  (1, 'haricots-noirs', 1::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'cumin', 2::numeric, 'cc', null),
  (8, 'paprika-fume', 1::numeric, 'cc', null),
  (9, 'piment', 1::numeric, 'pincee', null),
  (10, 'riz', 220::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'citron-vert', 1::numeric, null, null),
  (13, 'cheddar', 80::numeric, null, null),
  (14, 'huile-olive', 2::numeric, 'cs', null),
  (15, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chili-sin-carne-express-aux-haricots-rouges-et-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-boulgour-pois-chiches-poeles-courgettes-et-sauce-tahini', 'recette', 'Bol de boulgour, pois chiches poêlés, courgettes et sauce tahini', 'vegetarien', 'bol', 'boulgour', array['printemps', 'ete']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, à couvert.","Rincer et bien éponger les pois chiches. Les faire dorer 6 min dans 2 cs d’huile avec le cumin, le paprika et une pincée de sel : ils deviennent croustillants.","Couper les courgettes en demi-rondelles, les faire sauter 5 min à feu vif dans le reste d’huile. Saler.","Sauce : mélanger le tahini, le jus du citron, l’ail râpé et 4 à 5 cs d’eau jusqu’à obtenir une sauce lisse et coulante.","Composer les bols : boulgour, courgettes, tomates cerises coupées, pois chiches. Napper de sauce et parsemer de persil."]'::jsonb, 'Le tahini (purée de sésame) épaissit d’abord au contact du citron, puis se détend avec l’eau : c’est normal. Sauce à part dans la boîte à lunch.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-chiches', 2::numeric, null, null),
  (1, 'boulgour', 220::numeric, null, null),
  (2, 'courgette', 500::numeric, null, null),
  (3, 'tomate-cerise', 250::numeric, null, null),
  (4, 'tahini', 3::numeric, 'cs', null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'ail', 1::numeric, null, null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'paprika', 1::numeric, 'cc', null),
  (9, 'persil', 1::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-boulgour-pois-chiches-poeles-courgettes-et-sauce-tahini' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-de-pois-chiches-et-chou-fleur', 'recette', 'Curry de pois chiches et chou-fleur', 'vegetarien', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz. Détailler le chou-fleur en petits bouquets (plus ils sont petits, plus ils cuisent vite).","Faire dorer les bouquets 5 min dans l’huile à feu vif, puis ajouter l’oignon émincé, l’ail et le gingembre râpés et cuire 2 min.","Ajouter le garam masala et le curcuma, remuer 30 s, puis les tomates, le lait de coco, les pois chiches rincés et 10 cl d’eau.","Couvrir et laisser mijoter 10 min : le chou-fleur doit être tendre mais encore un peu ferme.","Ajouter les épinards, laisser fondre 1 min, saler. Servir avec le riz et la coriandre."]'::jsonb, 'Faire dorer le chou-fleur avant de le mijoter lui donne un goût de noisette. Se garde 4 jours au réfrigérateur.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-chiches', 2::numeric, null, null),
  (1, 'chou-fleur', 1::numeric, null, null),
  (2, 'epinards-frais', 150::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'lait-coco', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 10::numeric, null, null),
  (8, 'garam-masala', 2::numeric, 'cc', null),
  (9, 'curcuma', 1::numeric, 'cc', null),
  (10, 'riz', 220::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-de-pois-chiches-et-chou-fleur' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quesadillas-aux-haricots-noirs-mais-et-cheddar', 'recette', 'Quesadillas aux haricots noirs, maïs et cheddar', 'vegetarien', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Rincer les haricots noirs et les écraser grossièrement à la fourchette avec le cumin, le paprika et le jus d’un demi-citron vert.","Mélanger le maïs égoutté, la moitié de l’oignon rouge finement émincé et le cheddar râpé.","Tartiner 4 tortillas d’écrasé de haricots, répartir le mélange au fromage et refermer avec les 4 autres tortillas.","Cuire chaque quesadilla 2 à 3 min de chaque côté dans une poêle à peine huilée, à feu moyen, jusqu’à ce que le fromage fonde. Couper en quarts.","Servir avec une salade de tomates, du reste d’oignon, de la coriandre et du jus de citron vert."]'::jsonb, 'Retourner la quesadilla à l’aide d’une assiette. Elles se réchauffent à la poêle à sec, 2 min par face, pour rester croustillantes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tortilla', 8::numeric, null, null),
  (1, 'haricots-noirs', 2::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'cheddar', 150::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'tomate', 300::numeric, null, null),
  (6, 'salade', 1::numeric, null, null),
  (7, 'citron-vert', 1::numeric, null, null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'paprika-fume', 0.5::numeric, 'cc', null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'huile-olive', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quesadillas-aux-haricots-noirs-mais-et-cheddar' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('shakshuka-aux-pois-chiches-et-epinards', 'recette', 'Shakshuka aux pois chiches et épinards', 'vegetarien', 'omelette', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Émincer l’oignon et l’ail, les faire revenir 4 min dans l’huile dans une grande poêle avec couvercle.","Ajouter le cumin et le paprika, puis les tomates, les pois chiches rincés et le sel. Laisser mijoter 8 min pour réduire la sauce.","Ajouter les épinards et remuer jusqu’à ce qu’ils fondent.","Creuser 8 petits puits dans la sauce et y casser les œufs. Couvrir et cuire 5 à 7 min à feu doux : les blancs sont pris, les jaunes encore coulants.","Émietter la feta, parsemer de coriandre et servir avec le pain grillé."]'::jsonb, 'Pour la boîte à lunch, cuire les œufs un peu plus longtemps (jaune pris). Les pois chiches rendent le plat plus complet qu’une shakshuka classique.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'tomates-concassees', 2::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'epinards-frais', 200::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'cumin', 1::numeric, 'cc', null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'feta', 100::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'pain-campagne', 300::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'shakshuka-aux-pois-chiches-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-lentilles-betterave-feta-et-noix', 'recette', 'Salade de lentilles, betterave, feta et noix', 'vegetarien', 'salade', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 0, null, true, false, null, array[]::text[], '["Rincer et égoutter les lentilles.","Vinaigrette : moutarde, vinaigre balsamique, huile, sel, poivre et échalote ciselée.","Couper les betteraves cuites en dés et les mélanger aux lentilles et à la vinaigrette.","Ajouter la feta émiettée et les noix concassées.","Servir sur la roquette, avec le pain."]'::jsonb, 'La betterave colore tout en rose : pour une jolie présentation, l’ajouter au dernier moment. Roquette à part dans la boîte à lunch.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-boite', 2::numeric, null, null),
  (1, 'betterave', 400::numeric, null, 'cuite'),
  (2, 'feta', 150::numeric, null, null),
  (3, 'noix', 50::numeric, null, null),
  (4, 'roquette', 100::numeric, null, null),
  (5, 'echalote', 1::numeric, null, null),
  (6, 'vinaigre-balsamique', 2::numeric, 'cs', null),
  (7, 'moutarde', 1::numeric, 'cc', null),
  (8, 'huile-olive', 3::numeric, 'cs', null),
  (9, 'pain-campagne', 200::numeric, null, null),
  (10, 'sel', 1::numeric, 'pincee', null),
  (11, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-lentilles-betterave-feta-et-noix' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('minestrone-express-aux-haricots-blancs-et-pesto', 'recette', 'Minestrone express aux haricots blancs et pesto', 'vegetarien', 'soupe', 'pâtes', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Couper les carottes en petits dés, les courgettes en dés, émincer le poireau et l’ail.","Faire revenir le poireau, les carottes et l’ail 4 min dans l’huile dans un faitout.","Ajouter les tomates, le bouillon et 1,2 L d’eau. Porter à ébullition.","Ajouter les coquillettes et les courgettes, cuire 8 min. Ajouter les haricots blancs rincés et les épinards, cuire 2 min.","Servir avec une cuillerée de pesto et le parmesan râpé dans chaque bol."]'::jsonb, 'Les pâtes gonflent en attendant : pour les boîtes à lunch, ajouter un peu d’eau au réchauffage.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-blancs', 2::numeric, null, null),
  (1, 'coquillettes', 120::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'carotte', 250::numeric, null, null),
  (4, 'poireau', 1::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'epinards-frais', 150::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'bouillon', 2::numeric, null, null),
  (9, 'pesto', 60::numeric, null, null),
  (10, 'parmesan', 50::numeric, null, null),
  (11, 'huile-olive', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'minestrone-express-aux-haricots-blancs-et-pesto' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('nouilles-sautees-au-tofu-edamame-et-sauce-cacahuete', 'recette', 'Nouilles sautées au tofu, edamame et sauce cacahuète', 'vegetarien', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les nouilles selon le paquet, les égoutter. Cuire les edamame 4 min dans la même eau.","Sauce : mélanger le beurre de cacahuète, la sauce soja, le jus du citron vert, le gingembre et l’ail râpés et 6 cs d’eau chaude.","Couper le tofu en cubes, bien les éponger, puis les faire dorer 6 min dans l’huile à feu vif en les retournant.","Ajouter le chou chinois émincé et les carottes en julienne, faire sauter 3 min.","Ajouter les nouilles, les edamame et la sauce, mélanger 1 min. Parsemer de cacahuètes concassées."]'::jsonb, 'Presser le tofu entre deux torchons 10 min avant de le cuire : il dore mieux et absorbe la sauce.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tofu', 400::numeric, null, null),
  (1, 'nouilles', 250::numeric, null, null),
  (2, 'edamame', 200::numeric, null, null),
  (3, 'chou-chinois', 0.5::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'beurre-cacahuete', 3::numeric, 'cs', null),
  (6, 'sauce-soja', 3::numeric, 'cs', null),
  (7, 'citron-vert', 1::numeric, null, null),
  (8, 'gingembre', 10::numeric, null, null),
  (9, 'ail', 2::numeric, null, null),
  (10, 'cacahuetes', 40::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'nouilles-sautees-au-tofu-edamame-et-sauce-cacahuete' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-completes-au-brocoli-pois-chiches-et-parmesan', 'recette', 'Pâtes complètes au brocoli, pois chiches et parmesan', 'vegetarien', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Porter une grande casserole d’eau salée à ébullition. Couper le brocoli en petits bouquets et émincer finement les tiges épluchées.","Cuire les pâtes. 4 min avant la fin, ajouter le brocoli dans la même eau. Garder un verre d’eau de cuisson, égoutter.","Pendant ce temps, faire dorer les pois chiches rincés et épongés 5 min dans 3 cs d’huile, ajouter l’ail émincé et le piment pour 1 min.","Ajouter les pâtes et le brocoli, le zeste du citron, le parmesan râpé et un peu d’eau de cuisson. Mélanger vivement : le brocoli se défait un peu et fait une sauce.","Finir avec le reste d’huile et un filet de jus de citron."]'::jsonb, 'Les pâtes complètes apportent deux fois plus de fibres. Ne pas jeter les tiges du brocoli : elles sont tendres une fois épluchées.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates-completes', 300::numeric, null, null),
  (1, 'brocoli', 500::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'parmesan', 60::numeric, null, null),
  (6, 'piment', 1::numeric, 'pincee', null),
  (7, 'huile-olive', 4::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-completes-au-brocoli-pois-chiches-et-parmesan' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('couscous-express-aux-pois-chiches-et-legumes', 'recette', 'Couscous express aux pois chiches et légumes', 'vegetarien', 'couscous', 'semoule', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Couper les carottes et les navets en petits dés (1 cm), les courgettes en dés plus gros. Émincer l’oignon.","Faire revenir l’oignon 3 min dans l’huile dans une sauteuse. Ajouter les carottes, les navets et le ras-el-hanout, remuer 1 min.","Ajouter les tomates, la harissa, le bouillon et 30 cl d’eau. Couvrir et cuire 8 min, puis ajouter les courgettes, les pois chiches rincés et les raisins secs et cuire encore 7 min.","Pendant ce temps, faire gonfler la semoule 5 min à couvert dans 25 cl d’eau bouillante salée, puis l’égrainer à la fourchette.","Servir la semoule avec les légumes, leur bouillon et la coriandre."]'::jsonb, 'Couper les légumes racines petits, c’est ce qui permet un couscous en 30 min. Bouillon à part dans la boîte à lunch pour que la semoule reste légère.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'semoule-complete', 240::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'courgette', 400::numeric, null, null),
  (3, 'carotte', 300::numeric, null, null),
  (4, 'navet', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'tomates-concassees', 1::numeric, null, null),
  (7, 'ras-el-hanout', 2::numeric, 'cc', null),
  (8, 'harissa', 1::numeric, 'cc', null),
  (9, 'raisins-secs', 40::numeric, null, null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'couscous-express-aux-pois-chiches-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-sarrasin-tempeh-caramelise-et-legumes-croquants', 'recette', 'Bol de sarrasin, tempeh caramélisé et légumes croquants', 'vegetarien', 'bol', 'sarrasin', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, false, null, array[]::text[], '["Cuire le sarrasin 10 à 12 min à l’eau bouillante salée, comme des pâtes. L’égoutter et le rincer rapidement. Cuire les edamame 4 min dans la même eau.","Couper le tempeh en fines tranches. Les faire dorer 3 min de chaque côté dans l’huile.","Mélanger la sauce soja, le sirop d’érable et le gingembre râpé. Verser sur le tempeh et laisser caraméliser 1 min.","Râper les carottes, émincer finement le chou rouge, couper le concombre en dés. Les assaisonner avec le vinaigre de riz.","Composer les bols : sarrasin, légumes croquants, edamame et tempeh. Parsemer de sésame."]'::jsonb, 'Le tempeh (soja fermenté) est plus riche en fibres et en protéines que le tofu. Le sarrasin en grains a un goût de noisette ; on le trouve au rayon riz ou bio.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tempeh', 300::numeric, null, null),
  (1, 'sarrasin', 240::numeric, null, null),
  (2, 'edamame', 150::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'concombre', 1::numeric, null, null),
  (5, 'chou-rouge', 0.25::numeric, null, null),
  (6, 'sauce-soja', 3::numeric, 'cs', null),
  (7, 'sirop-erable', 1::numeric, 'cs', null),
  (8, 'vinaigre-riz', 2::numeric, 'cs', null),
  (9, 'gingembre', 10::numeric, null, null),
  (10, 'graines-sesame', 1::numeric, 'cs', null),
  (11, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bol-de-sarrasin-tempeh-caramelise-et-legumes-croquants' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('haricots-blancs-a-la-tomate-et-aux-epinards-oeufs-mollets', 'recette', 'Haricots blancs à la tomate et aux épinards, œufs mollets', 'vegetarien', 'mijote', 'haricots', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail émincés 4 min dans l’huile.","Ajouter le paprika fumé et le thym, puis les tomates, les haricots rincés et 10 cl d’eau. Laisser mijoter 10 min.","Pendant ce temps, cuire les œufs 6 min dans l’eau bouillante, les plonger dans l’eau froide et les écaler.","Ajouter les épinards aux haricots et laisser fondre 2 min. Saler.","Servir avec les œufs coupés en deux, le parmesan râpé et le pain grillé."]'::jsonb, 'Pour la boîte à lunch, cuire les œufs 9 min (durs). Version « baked beans » maison, bien moins sucrée que la conserve.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-blancs', 2::numeric, null, null),
  (1, 'tomates-concassees', 1::numeric, null, null),
  (2, 'epinards-frais', 300::numeric, null, null),
  (3, 'oeuf', 6::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'paprika-fume', 1::numeric, 'cc', null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'parmesan', 40::numeric, null, null),
  (9, 'pain-campagne', 250::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'haricots-blancs-a-la-tomate-et-aux-epinards-oeufs-mollets' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('veloute-de-lentilles-corail-et-carottes-tartines-au-comte', 'recette', 'Velouté de lentilles corail et carottes, tartines au comté', 'vegetarien', 'soupe', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array['mixeur']::text[], '["Éplucher les carottes et les couper en fines rondelles. Émincer l’oignon. Rincer les lentilles.","Faire revenir l’oignon 3 min dans l’huile, ajouter le cumin, puis les carottes, les lentilles, le bouillon et 1,2 L d’eau.","Cuire 18 min à frémissement : les carottes doivent être tendres.","Mixer avec le lait de coco jusqu’à obtenir un velouté lisse. Saler et ajouter le jus du citron.","Pendant la cuisson, faire griller les tartines de pain couvertes de comté râpé à la poêle couverte, 3 min. Servir avec le velouté."]'::jsonb, 'Les lentilles corail épaississent le velouté et le rendent rassasiant. Se congèle en portions.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-corail', 250::numeric, null, null),
  (1, 'carotte', 500::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'cumin', 2::numeric, 'cc', null),
  (4, 'lait-coco', 100::numeric, null, null),
  (5, 'bouillon', 1::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'pain-campagne', 250::numeric, null, null),
  (8, 'comte', 100::numeric, null, null),
  (9, 'huile-olive', 1::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'veloute-de-lentilles-corail-et-carottes-tartines-au-comte' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gnocchis-poeles-aux-petits-pois-courgettes-et-pesto', 'recette', 'Gnocchis poêlés aux petits pois, courgettes et pesto', 'vegetarien', 'poelee', 'gnocchis', array['printemps', 'ete']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Couper les courgettes en petits dés.","Faire dorer les gnocchis 6 à 8 min dans l’huile à feu moyen, sans les cuire à l’eau avant, en les retournant : ils deviennent croustillants dehors et fondants dedans.","Ajouter les courgettes et les petits pois surgelés, cuire 4 min.","Ajouter les épinards, laisser fondre 1 min, puis le pesto et le zeste du citron. Mélanger.","Servir avec le parmesan râpé."]'::jsonb, 'Les gnocchis poêlés directement sont bien meilleurs que bouillis. Les petits pois apportent fibres et protéines.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'gnocchi', 750::numeric, null, null),
  (1, 'petits-pois', 300::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'epinards-frais', 200::numeric, null, null),
  (4, 'pesto', 80::numeric, null, null),
  (5, 'parmesan', 40::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'huile-olive', 2::numeric, 'cs', null),
  (8, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gnocchis-poeles-aux-petits-pois-courgettes-et-pesto' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('riz-saute-aux-oeufs-edamame-et-petits-pois', 'recette', 'Riz sauté aux œufs, edamame et petits pois', 'vegetarien', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz 12 min, puis l’étaler sur une plaque ou une grande assiette pour qu’il refroidisse et sèche (ou utiliser un reste de riz de la veille).","Couper les carottes en petits dés, émincer les oignons nouveaux, râper l’ail et le gingembre.","Battre les œufs, les cuire en omelette brouillée dans 1 cs d’huile, réserver.","Faire sauter les carottes 3 min dans le reste d’huile à feu vif, ajouter les edamame, les petits pois, l’ail, le gingembre et le blanc des oignons, 3 min.","Ajouter le riz et le faire sauter 3 min sans trop remuer. Ajouter la sauce soja, l’huile de sésame et les œufs. Parsemer du vert des oignons."]'::jsonb, 'Le secret du riz sauté : un riz froid et sec, sinon il colle. Pratique pour finir un reste de riz.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 240::numeric, null, null),
  (1, 'oeuf', 6::numeric, null, null),
  (2, 'edamame', 200::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'oignon-nouveau', 3::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 10::numeric, null, null),
  (8, 'sauce-soja', 4::numeric, 'cs', null),
  (9, 'huile-sesame', 1::numeric, 'cs', null),
  (10, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'riz-saute-aux-oeufs-edamame-et-petits-pois' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-curry-express-pois-chiches-et-epinards', 'recette', 'Poulet au curry express, pois chiches et épinards', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le riz. Couper le poulet en morceaux de 2 cm.","Faire revenir l’oignon émincé 3 min dans l’huile, ajouter le poulet et le colorer 4 min.","Ajouter l’ail et le gingembre râpés, le curry et le garam masala, remuer 1 min.","Verser les tomates, le lait de coco et les pois chiches rincés. Laisser mijoter 8 min.","Ajouter les épinards, laisser fondre 1 min, saler. Servir avec le riz et la coriandre."]'::jsonb, 'Les pois chiches permettent de mettre moins de viande sans perdre en protéines. Se garde 3 jours et se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'pois-chiches', 1::numeric, null, null),
  (2, 'epinards-frais', 300::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'lait-coco', 200::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 10::numeric, null, null),
  (8, 'curry', 2::numeric, 'cc', null),
  (9, 'garam-masala', 1::numeric, 'cc', null),
  (10, 'riz', 220::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'huile-neutre', 1::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-au-curry-express-pois-chiches-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poelee-de-boeuf-hache-haricots-rouges-et-patate-douce', 'recette', 'Poêlée de bœuf haché, haricots rouges et patate douce', 'viande', 'chili', 'patate douce', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Éplucher les patates douces et les couper en dés de 1 cm (petits, pour qu’ils cuisent vite).","Les faire dorer 5 min dans l’huile dans une grande sauteuse, puis ajouter 10 cl d’eau, couvrir et cuire 6 min.","Pousser les patates douces sur le côté, ajouter l’oignon émincé et le bœuf haché, cuire 4 min en émiettant la viande.","Ajouter l’ail, le cumin, le paprika fumé, les tomates, les haricots rouges rincés et le maïs. Laisser mijoter 5 min.","Saler, ajouter le jus du citron vert et la coriandre."]'::jsonb, 'Un plat complet dans une seule sauteuse. Les haricots rouges remplacent une partie de la viande : plus de fibres, moins de gras.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache', 400::numeric, null, null),
  (1, 'haricots-rouges', 1::numeric, null, null),
  (2, 'patate-douce', 800::numeric, null, null),
  (3, 'mais', 1::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'paprika-fume', 1::numeric, 'cc', null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'citron-vert', 1::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poelee-de-boeuf-hache-haricots-rouges-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('keftas-d-agneau-semoule-complete-et-salade-concombre-menthe', 'recette', 'Keftas d’agneau, semoule complète et salade concombre-menthe', 'viande', 'boulettes', 'semoule', array['printemps', 'ete']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Mélanger l’agneau haché avec la moitié de l’oignon râpé, le cumin, la coriandre moulue, la moitié du persil haché et 1/2 cc de sel. Former 16 petites boulettes allongées.","Les cuire 8 à 10 min dans 1 cs d’huile à feu moyen en les retournant, jusqu’à ce qu’elles soient bien dorées.","Pendant ce temps, faire gonfler la semoule 5 min à couvert dans 22 cl d’eau bouillante salée, l’égrainer avec 1 cs d’huile et ajouter les pois chiches rincés.","Salade : couper le concombre et les tomates en dés, ajouter le reste d’oignon émincé, la menthe ciselée, le jus du citron et le reste d’huile.","Servir les keftas sur la semoule, avec la salade et le reste de persil."]'::jsonb, 'Avoir les mains mouillées pour former les boulettes : la viande ne colle pas. Les keftas se mangent aussi froides.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-hache', 400::numeric, null, null),
  (1, 'semoule-complete', 220::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'tomate', 300::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'menthe', 1::numeric, null, null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'coriandre-moulue', 1::numeric, 'cc', null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'keftas-d-agneau-semoule-complete-et-salade-concombre-menthe' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-saute-au-brocoli-edamame-et-cajou', 'recette', 'Poulet sauté au brocoli, edamame et cajou', 'viande', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire le riz. Couper le poulet en lanières, le brocoli en petits bouquets, les carottes en fines rondelles.","Sauce : mélanger la sauce soja, la sauce hoisin, la Maïzena et 8 cl d’eau.","Faire griller les noix de cajou 2 min à sec dans le wok, réserver.","Saisir le poulet 4 min dans 1 cs d’huile à feu vif, réserver. Faire sauter le brocoli, les carottes et les edamame 4 min avec le reste d’huile et 3 cs d’eau.","Ajouter l’ail et le gingembre râpés, le poulet et la sauce, mélanger 1 à 2 min jusqu’à ce qu’elle nappe. Parsemer de cajou et servir avec le riz."]'::jsonb, 'Saisir le poulet et les légumes séparément pour qu’ils dorent au lieu de bouillir.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'brocoli', 500::numeric, null, null),
  (2, 'edamame', 250::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'noix-cajou', 50::numeric, null, null),
  (5, 'sauce-soja', 4::numeric, 'cs', null),
  (6, 'sauce-hoisin', 2::numeric, 'cs', null),
  (7, 'gingembre', 10::numeric, null, null),
  (8, 'ail', 2::numeric, null, null),
  (9, 'maizena', 1::numeric, 'cc', null),
  (10, 'riz', 240::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-saute-au-brocoli-edamame-et-cajou' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dinde-a-la-moutarde-lentilles-et-carottes', 'recette', 'Dinde à la moutarde, lentilles et carottes', 'viande', 'poelee', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Mettre le riz à cuire 12 min à l’eau bouillante salée. Éplucher les carottes et les couper en fines rondelles. Les cuire 10 min à couvert dans une casserole avec 10 cl d’eau, le thym et une pincée de sel.","Ajouter les lentilles rincées et chauffer 3 min.","Couper la dinde en lanières. La saisir 4 min dans l’huile à feu vif, saler et poivrer, réserver.","Dans la même poêle, faire suer les échalotes ciselées 2 min, ajouter la moutarde et la crème de riz, laisser épaissir 2 min. Remettre la dinde.","Servir la dinde et sa sauce sur les lentilles aux carottes, avec le riz, parsemer de persil."]'::jsonb, 'La crème de riz remplace la crème : la sauce reste onctueuse sans lactose.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'dinde-escalope', 500::numeric, null, null),
  (1, 'lentilles-boite', 2::numeric, null, null),
  (2, 'carotte', 400::numeric, null, null),
  (3, 'echalote', 2::numeric, null, null),
  (4, 'moutarde-ancienne', 2::numeric, 'cs', null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'thym', 0.5::numeric, 'cc', null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'riz', 160::numeric, null, null),
  (9, 'huile-olive', 2::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dinde-a-la-moutarde-lentilles-et-carottes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pave-de-boeuf-poelee-de-flageolets-haricots-verts-et-champignons', 'recette', 'Pavé de bœuf, poêlée de flageolets, haricots verts et champignons', 'viande', 'poelee', 'haricots', array['automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Sortir les pavés du réfrigérateur 15 min avant. Cuire les haricots verts 7 min à l’eau bouillante salée, les égoutter.","Faire dorer les champignons émincés 5 min dans 1 cs d’huile à feu vif. Ajouter les échalotes, l’ail et le thym, 2 min.","Ajouter les flageolets rincés et les haricots verts, réchauffer 3 min. Saler, poivrer.","Saisir les pavés dans le reste d’huile très chaude : 2 à 3 min par face pour une cuisson saignante à rosée. Saler et laisser reposer 3 min sous une feuille d’aluminium.","Trancher les pavés et les servir sur la poêlée, avec le persil et le pain."]'::jsonb, 'Le repos de la viande après cuisson garde le jus à l’intérieur. Pour la boîte à lunch, trancher finement et réchauffer très peu.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-steak', 500::numeric, null, null),
  (1, 'flageolets', 2::numeric, null, null),
  (2, 'haricots-verts', 400::numeric, null, null),
  (3, 'champignon', 250::numeric, null, null),
  (4, 'echalote', 2::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'thym', 0.5::numeric, 'cc', null),
  (7, 'persil', 0.5::numeric, null, null),
  (8, 'pain-campagne', 200::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 1::numeric, 'pincee', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pave-de-boeuf-poelee-de-flageolets-haricots-verts-et-champignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('fajitas-de-poulet-aux-haricots-noirs', 'recette', 'Fajitas de poulet aux haricots noirs', 'viande', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Couper le poulet en lanières. Les mélanger avec le cumin, le paprika fumé, le jus d’un citron vert, 1 cs d’huile et le sel.","Émincer les oignons rouges, couper les courgettes en bâtonnets.","Saisir le poulet 5 min à feu vif dans une grande poêle, réserver. Faire sauter les oignons et les courgettes 5 min dans le reste d’huile. Ajouter les haricots noirs rincés et le poulet, 2 min.","Écraser l’avocat avec le reste du jus de citron vert et une pincée de sel. Couper les tomates en dés.","Réchauffer les tortillas 20 s chacune dans une poêle sèche. Garnir de salade, de poulet aux légumes, de tomates, d’avocat et de coriandre."]'::jsonb, 'Pour la boîte à lunch, emporter la garniture à part et rouler les tortillas au moment du repas.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'tortilla', 8::numeric, null, null),
  (2, 'haricots-noirs', 1::numeric, null, null),
  (3, 'oignon-rouge', 2::numeric, null, null),
  (4, 'courgette', 300::numeric, null, null),
  (5, 'tomate', 300::numeric, null, null),
  (6, 'avocat', 1::numeric, null, null),
  (7, 'salade', 0.5::numeric, null, null),
  (8, 'citron-vert', 2::numeric, null, null),
  (9, 'cumin', 1::numeric, 'cc', null),
  (10, 'paprika-fume', 1::numeric, 'cc', null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'fajitas-de-poulet-aux-haricots-noirs' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('porc-au-paprika-haricots-blancs-et-epinards', 'recette', 'Porc au paprika, haricots blancs et épinards', 'viande', 'mijote', 'haricots', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Saisir l’émincé de porc 4 min dans l’huile à feu vif, saler et réserver.","Dans la même sauteuse, faire revenir l’oignon et l’ail émincés 4 min.","Ajouter le paprika fumé et le thym, puis les tomates, les haricots blancs rincés et 10 cl d’eau. Laisser mijoter 8 min.","Remettre le porc et ajouter les épinards. Cuire 2 min jusqu’à ce qu’ils fondent.","Servir avec le pain grillé."]'::jsonb, 'Le paprika fumé donne un goût de chorizo sans charcuterie. Se réchauffe très bien.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'porc-emince', 450::numeric, null, null),
  (1, 'haricots-blancs', 2::numeric, null, null),
  (2, 'epinards-frais', 300::numeric, null, null),
  (3, 'tomates-concassees', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'paprika-fume', 2::numeric, 'cc', null),
  (7, 'thym', 0.5::numeric, 'cc', null),
  (8, 'pain-campagne', 200::numeric, null, null),
  (9, 'huile-olive', 2::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'porc-au-paprika-haricots-blancs-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-citron-thym-boulgour-aux-legumes-et-pois-chiches', 'recette', 'Poulet citron-thym, boulgour aux légumes et pois chiches', 'viande', 'poelee', 'boulgour', array['printemps', 'ete']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, à couvert.","Couper le poulet en morceaux, le mélanger avec le zeste d’un citron, le thym, l’ail râpé et 1 cs d’huile.","Faire sauter les courgettes en dés et l’oignon rouge émincé 5 min dans 1 cs d’huile, ajouter les tomates cerises coupées en deux et les pois chiches rincés, 2 min. Mélanger au boulgour.","Cuire le poulet 6 à 7 min à feu moyen-vif dans le reste d’huile, jusqu’à ce qu’il soit doré et cuit au centre. Arroser du jus d’un citron.","Servir le poulet sur le boulgour, avec le persil haché et le second citron en quartiers."]'::jsonb, 'Le boulgour aux légumes se mange chaud ou froid : parfait pour la boîte à lunch.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'boulgour', 220::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'courgette', 300::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'citron', 2::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'ail', 2::numeric, null, null),
  (9, 'persil', 1::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-citron-thym-boulgour-aux-legumes-et-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-hache-au-basilic-thai-haricots-verts-et-riz', 'recette', 'Bœuf haché au basilic thaï, haricots verts et riz', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire le riz. Couper les haricots verts en tronçons de 3 cm.","Faire sauter les haricots verts et les edamame 5 min dans l’huile à feu vif avec 3 cs d’eau.","Ajouter l’oignon émincé, l’ail haché et le piment, 2 min. Ajouter le bœuf haché et cuire 4 min en l’émiettant.","Ajouter la sauce poisson, la sauce soja et le sucre, mélanger 1 min.","Hors du feu, ajouter les feuilles de basilic et le jus du citron vert. Servir avec le riz."]'::jsonb, 'Inspiré du « pad kra pao » thaï. Le basilic se met hors du feu pour garder son parfum.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-hache', 400::numeric, null, null),
  (1, 'haricots-verts', 500::numeric, null, null),
  (2, 'edamame', 250::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'piment', 1::numeric, 'pincee', null),
  (6, 'sauce-poisson', 2::numeric, 'cs', null),
  (7, 'sauce-soja', 2::numeric, 'cs', null),
  (8, 'sucre', 1::numeric, 'cc', null),
  (9, 'basilic', 1::numeric, null, null),
  (10, 'citron-vert', 1::numeric, null, null),
  (11, 'riz', 240::numeric, null, null),
  (12, 'huile-neutre', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'boeuf-hache-au-basilic-thai-haricots-verts-et-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-de-nouilles-au-poulet-facon-pho', 'recette', 'Soupe de nouilles au poulet, façon pho', 'viande', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Dans un faitout, porter 1,5 L d’eau à ébullition avec le bouillon, le gingembre en lamelles, la badiane et la cannelle. Laisser frémir 10 min.","Pendant ce temps, faire tremper les nouilles de riz selon le paquet et les égoutter. Émincer le pak choï, les champignons, les carottes en fines rondelles et les oignons nouveaux.","Couper le poulet en tranches très fines. Retirer la badiane et le gingembre du bouillon, ajouter la sauce poisson, les carottes et les champignons, 3 min.","Ajouter le poulet et le pak choï, cuire 3 min à frémissement.","Répartir les nouilles dans les bols, verser le bouillon brûlant avec le poulet et les légumes. Garnir de germes de soja, d’oignon nouveau, de coriandre et de citron vert."]'::jsonb, 'Pour la boîte à lunch, garder les nouilles à part et les ajouter au bouillon réchauffé.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 400::numeric, null, null),
  (1, 'nouilles-riz', 360::numeric, null, null),
  (2, 'bouillon', 2::numeric, null, null),
  (3, 'gingembre', 20::numeric, null, null),
  (4, 'badiane', 2::numeric, null, null),
  (5, 'cannelle', 1::numeric, 'pincee', null),
  (6, 'sauce-poisson', 2::numeric, 'cs', null),
  (7, 'pak-choi', 2::numeric, null, null),
  (8, 'carotte', 200::numeric, null, null),
  (9, 'champignon', 150::numeric, null, null),
  (10, 'germes-soja', 150::numeric, null, null),
  (11, 'oignon-nouveau', 3::numeric, null, null),
  (12, 'coriandre', 1::numeric, null, null),
  (13, 'citron-vert', 2::numeric, null, null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-de-nouilles-au-poulet-facon-pho' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-cremeux-aux-haricots-blancs-tomates-sechees-et-epinards', 'recette', 'Poulet crémeux aux haricots blancs, tomates séchées et épinards', 'viande', 'poelee', 'haricots', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Mettre le riz à cuire 12 min à l’eau bouillante salée. Couper le poulet en morceaux, saler. Le faire dorer 6 min dans l’huile, réserver.","Dans la même poêle, faire revenir l’ail émincé et les tomates séchées en lanières 1 min avec l’origan.","Ajouter les haricots blancs rincés, la crème de riz et 5 cl d’eau. Laisser épaissir 4 min.","Ajouter les épinards et le poulet, cuire 3 min jusqu’à ce que les épinards fondent et que le poulet soit bien chaud.","Parsemer de parmesan et de basilic, servir avec le riz."]'::jsonb, 'L’huile des tomates séchées peut remplacer l’huile d’olive pour plus de goût.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 450::numeric, null, null),
  (1, 'haricots-blancs', 2::numeric, null, null),
  (2, 'tomates-sechees', 60::numeric, null, null),
  (3, 'epinards-frais', 300::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'creme-riz', 150::numeric, null, null),
  (6, 'parmesan', 40::numeric, null, null),
  (7, 'basilic', 0.5::numeric, null, null),
  (8, 'origan', 0.5::numeric, 'cc', null),
  (9, 'riz', 160::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'poulet-cremeux-aux-haricots-blancs-tomates-sechees-et-epinards' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('agneau-hache-aux-lentilles-corail-et-legumes-a-la-marocaine', 'recette', 'Agneau haché aux lentilles corail et légumes, à la marocaine', 'viande', 'mijote', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Couper les carottes en petits dés, les courgettes en dés plus gros, émincer l’oignon. Rincer les lentilles.","Faire revenir l’agneau haché et l’oignon 4 min dans l’huile en émiettant la viande.","Ajouter le ras-el-hanout et le cumin, puis les carottes, les lentilles, les tomates et 40 cl d’eau. Cuire 10 min.","Ajouter les courgettes et cuire encore 6 min : les lentilles se défont et épaississent la sauce.","Saler, ajouter le jus du citron et la coriandre. Servir avec les pitas réchauffées."]'::jsonb, 'Un peu d’agneau suffit : les lentilles corail apportent le reste des protéines. Se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'agneau-hache', 300::numeric, null, null),
  (1, 'lentilles-corail', 150::numeric, null, null),
  (2, 'carotte', 300::numeric, null, null),
  (3, 'courgette', 300::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'ras-el-hanout', 2::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'coriandre', 0.5::numeric, null, null),
  (9, 'citron', 1::numeric, null, null),
  (10, 'pain-pita', 4::numeric, null, null),
  (11, 'huile-olive', 1::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'agneau-hache-aux-lentilles-corail-et-legumes-a-la-marocaine' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-repas-de-poulet-boulgour-pois-chiches-et-crudites', 'recette', 'Salade-repas de poulet, boulgour, pois chiches et crudités', 'viande', 'salade', 'boulgour', array['printemps', 'ete']::text[], 4, 15, 15, null, true, false, null, array[]::text[], '["Cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, puis l’étaler pour qu’il refroidisse.","Assaisonner le poulet avec le paprika, le sel et 1 cs d’huile. Le cuire 5 à 6 min de chaque côté à feu moyen, puis le laisser tiédir et le trancher.","Couper le concombre en dés, les tomates cerises en deux, râper les carottes. Rincer les pois chiches.","Vinaigrette : jus du citron, reste d’huile, menthe ciselée.","Mélanger le boulgour, les crudités, les pois chiches et la vinaigrette. Ajouter le poulet et la feta émiettée."]'::jsonb, 'Se prépare la veille : le boulgour absorbe la vinaigrette sans ramollir.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'poulet-filet', 400::numeric, null, null),
  (1, 'boulgour', 200::numeric, null, null),
  (2, 'pois-chiches', 1::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'carotte', 200::numeric, null, null),
  (6, 'feta', 100::numeric, null, null),
  (7, 'menthe', 0.5::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'paprika', 1::numeric, 'cc', null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-repas-de-poulet-boulgour-pois-chiches-et-crudites' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

commit;
