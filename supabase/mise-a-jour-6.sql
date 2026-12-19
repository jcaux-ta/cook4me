-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.
-- Indépendant de la mise à jour 5 : les deux peuvent être lancées dans n'importe quel ordre.

-- Mise à jour 6 : valeurs nutritionnelles des ingrédients et bibliothèque de recettes enrichie
-- Valeurs pour 100 g (ou 100 ml si l'unité est ml), produit tel que pesé dans les fiches
-- (féculents et légumineuses secs, viandes et poissons crus, boîtes égouttées).
alter table ingredients add column if not exists kcal numeric;
alter table ingredients add column if not exists protein_g numeric;
alter table ingredients add column if not exists carbs_g numeric;
alter table ingredients add column if not exists fat_g numeric;
alter table ingredients add column if not exists fiber_g numeric;
alter table ingredients add column if not exists unit_weight numeric;  -- g par pièce (boîtes : poids égoutté)
alter table ingredients add column if not exists food_group text;      -- volaille, legumineuse, legume…
-- Astuces, variantes et conservation d'une fiche (communes, différentes de « Nos notes »)
alter table recipes add column if not exists tips text;

-- Ingrédients (valeurs nutritionnelles) et fiches de départ : 251 ingrédients, 301 recettes
begin;

-- Fiches de départ réécrites : on retire leurs anciens ingrédients si la fiche n'a pas été modifiée
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-au-curry-et-lait-de-coco' and is_seed and steps = '["Couper le poulet en cubes. Émincer l’oignon, hacher l’ail et râper le gingembre.","Faire revenir l’oignon 5 min dans l’huile, ajouter l’ail, le gingembre, le curry et le curcuma, remuer 1 min.","Ajouter le poulet et le faire dorer 5 min.","Verser les tomates et le lait de coco, saler, puis laisser mijoter 20 min à feu doux.","Pendant ce temps, cuire le riz. Servir parsemé de coriandre."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cuisses-de-poulet-roties-pommes-de-terre-et-carottes' and is_seed and steps = '["Préchauffer le four à 200 °C.","Couper les pommes de terre et les carottes en morceaux, les oignons en quartiers.","Tout mettre dans un grand plat avec l’ail en chemise, l’huile, le thym, la moitié du paprika, le sel et le poivre. Mélanger.","Poser les cuisses de poulet par-dessus, peau vers le haut, les frotter avec le reste du paprika et saler.","Enfourner 50 min, en arrosant les légumes à mi-cuisson."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'blanquette-de-veau-a-la-creme-de-riz' and is_seed and steps = '["Mettre la viande dans une cocotte, couvrir d’eau froide avec le bouillon, l’oignon coupé, le laurier et le thym. Porter à frémissement et écumer.","Ajouter les carottes en rondelles et cuire 1 h 15 à couvert, à feu doux.","Ajouter les champignons émincés et cuire encore 15 min.","Prélever 40 cl de bouillon. Délayer la Maïzena dans la crème de riz, verser dans le bouillon et épaissir 3 min.","Égoutter la viande et les légumes, napper de sauce, ajouter le jus de citron. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'boeuf-bourguignon' and is_seed and steps = '["Couper la viande en gros cubes. Faire dorer les lardons dans une cocotte, les retirer.","Saisir la viande en plusieurs fois dans l’huile, puis remettre les lardons. Saupoudrer de farine et remuer 2 min.","Ajouter les oignons émincés, l’ail, les carottes en rondelles, le vin, 30 cl d’eau, le bouillon, le thym et le laurier.","Couvrir et laisser mijoter 2 h 15 à feu très doux. Ajouter les champignons pour les 20 dernières minutes.","Cuire les pommes de terre à la vapeur ou à l’eau et servir avec le bourguignon (encore meilleur réchauffé)."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'chili-con-carne' and is_seed and steps = '["Faire revenir les oignons émincés 5 min dans l’huile, puis l’ail.","Ajouter le bœuf et le faire dorer en l’émiettant.","Ajouter le cumin, le piment, l’origan, le concentré et les tomates. Saler et mijoter 20 min.","Ajouter les haricots rouges et le maïs égouttés, cuire encore 10 min.","Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'hachis-parmentier' and is_seed and steps = '["Cuire les pommes de terre épluchées 20 min à l’eau salée. Préchauffer le four à 200 °C.","Faire revenir les oignons, l’ail et la carotte râpée dans 1 cs d’huile, ajouter le bœuf et le concentré, cuire 10 min.","Écraser les pommes de terre avec le lait chaud, le reste d’huile, la muscade, le sel et le poivre.","Étaler la viande dans le plat, couvrir de purée et parsemer d’emmental.","Gratiner 25 min au four."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'lasagnes-a-la-bolognaise' and is_seed and steps = '["Bolognaise : faire revenir oignon, ail et carotte hachés dans 1 cs d’huile, ajouter le bœuf, puis le coulis et l’origan. Mijoter 20 min.","Béchamel sans lactose : chauffer 4 cs d’huile, ajouter la farine, puis le lait petit à petit en fouettant jusqu’à épaississement. Saler, poivrer, muscader.","Préchauffer le four à 180 °C. Alterner dans le plat : bolognaise, feuilles de lasagnes, béchamel, sur 3 couches.","Finir par la béchamel, l’emmental et le parmesan.","Cuire 40 à 45 min. Laisser reposer 10 min avant de couper."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'spaghetti-bolognaise' and is_seed and steps = '["Hacher finement l’oignon, l’ail, la carotte et le céleri. Les faire revenir 8 min dans l’huile.","Ajouter le bœuf et le faire dorer.","Ajouter le coulis, le concentré, l’origan, saler et poivrer. Mijoter 25 min à couvert.","Cuire les spaghetti al dente, les mélanger à la sauce et servir avec le parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tajine-de-poulet-aux-citrons-et-olives' and is_seed and steps = '["Faire dorer les hauts de cuisse dans 2 cs d’huile, puis les réserver.","Faire fondre les oignons émincés et l’ail, ajouter les épices.","Remettre le poulet, ajouter 30 cl d’eau, le citron en quartiers, saler. Couvrir et mijoter 40 min.","Ajouter les olives et cuire 10 min de plus à découvert.","Préparer la semoule avec le reste d’huile et servir avec la coriandre."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'couscous-au-poulet-et-aux-legumes' and is_seed and steps = '["Faire dorer le poulet dans 2 cs d’huile dans une grande cocotte, ajouter l’oignon émincé.","Ajouter les épices, le concentré et 1,2 L d’eau. Saler et cuire 15 min.","Ajouter les carottes et les navets en tronçons, cuire 20 min.","Ajouter les courgettes et les pois chiches égouttés, cuire 15 min.","Préparer la semoule avec le reste d’huile et un peu de bouillon. Servir avec le bouillon à part."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'porc-au-caramel-et-riz' and is_seed and steps = '["Couper le porc en cubes. Faire un caramel brun avec le sucre et 2 cs d’eau dans une cocotte.","Hors du feu, ajouter 10 cl d’eau chaude (attention aux projections), puis la sauce soja et la sauce poisson.","Ajouter le porc, les oignons émincés, l’ail et le gingembre. Cuire 30 min à couvert, puis réduire à découvert.","Cuire le riz et les haricots verts. Poivrer généreusement le porc et servir."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'porc-aux-pommes-et-a-la-moutarde-puree' and is_seed and steps = '["Couper le filet mignon en médaillons, les dorer dans 1 cs d’huile et réserver.","Faire revenir l’oignon et les pommes en quartiers 5 min, déglacer au vin blanc.","Ajouter la crème de riz, la moutarde et le thym, remettre la viande et mijoter 15 min.","Cuire les pommes de terre et les écraser en purée avec le lait chaud et le reste d’huile. Saler et poivrer."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'saucisses-aux-lentilles' and is_seed and steps = '["Faire dorer les saucisses et les lardons dans une cocotte. Réserver les saucisses.","Ajouter l’oignon émincé, l’ail et les carottes en rondelles, faire revenir 5 min.","Ajouter les lentilles rincées, le bouillon, le laurier, le thym et 3 fois leur volume d’eau.","Remettre les saucisses et cuire 35 min à couvert. Ajouter la moutarde en fin de cuisson."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tartiflette' and is_seed and steps = '["Cuire les pommes de terre à l’eau 20 min, les éplucher et les couper en rondelles. Préchauffer le four à 200 °C.","Faire revenir les lardons et les oignons émincés, déglacer au vin blanc.","Dans le plat, alterner pommes de terre et lardons, verser la crème de riz et poivrer.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut.","Enfourner 25 min jusqu’à ce que ce soit bien gratiné."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-pates-au-jambon' and is_seed and steps = '["Cuire les pâtes 2 min de moins que le temps indiqué. Préchauffer le four à 200 °C.","Faire revenir les champignons émincés dans 1 cs d’huile.","Béchamel : chauffer le reste d’huile, ajouter la farine, puis le lait en fouettant jusqu’à épaississement. Assaisonner.","Mélanger pâtes, jambon en lanières, champignons et béchamel. Verser dans le plat et couvrir d’emmental.","Gratiner 20 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'quiche-lorraine-sans-creme' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer un moule avec la pâte et la piquer.","Faire dorer les lardons à sec et les répartir sur la pâte.","Battre les œufs avec le lait, la crème de riz, la muscade et le poivre (pas de sel, les lardons le sont).","Verser sur les lardons, parsemer d’emmental.","Cuire 40 min. Se mange chaud ou froid, avec une salade."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'boulettes-de-boeuf-a-la-tomate-et-semoule' and is_seed and steps = '["Mélanger le bœuf, l’œuf, la chapelure, la moitié du persil haché, le cumin, le paprika, le sel et le poivre. Former une vingtaine de boulettes.","Les faire dorer dans 1 cs d’huile, puis réserver.","Faire revenir l’oignon et l’ail, ajouter les courgettes en dés et les tomates. Cuire 10 min.","Remettre les boulettes dans la sauce et mijoter 15 min.","Servir avec la semoule et le reste de persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-teriyaki-brocoli-et-riz' and is_seed and steps = '["Préparer la sauce : sauce soja, miel, ail et gingembre râpés, Maïzena et 5 cl d’eau.","Cuire le riz. Détailler le brocoli en fleurettes et le cuire 4 min à la vapeur.","Saisir le poulet en lanières dans l’huile 6 min.","Verser la sauce et laisser napper 2 min. Ajouter le brocoli et l’huile de sésame."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'riz-cantonais-au-jambon-et-petits-pois' and is_seed and steps = '["Cuire le riz la veille ou 2 h avant et le laisser refroidir (il saute mieux).","Faire une omelette fine avec les œufs battus dans 1 cs d’huile, la couper en lanières.","Faire revenir l’oignon émincé, ajouter les petits pois et cuire 5 min.","Ajouter le riz et le reste d’huile, faire sauter 5 min à feu vif.","Ajouter le jambon en dés, l’omelette et la sauce soja. Poivrer."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'emince-de-dinde-aux-champignons-et-tagliatelles' and is_seed and steps = '["Couper la dinde en lanières et la faire dorer dans l’huile. Réserver.","Faire revenir les échalotes et les champignons émincés 8 min.","Ajouter la crème de riz et la moutarde, remettre la dinde, assaisonner et mijoter 5 min.","Cuire les tagliatelles, mélanger à la sauce et parsemer de persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'navarin-d-agneau-printanier' and is_seed and steps = '["Faire dorer l’agneau dans l’huile, ajouter l’oignon et l’ail, saupoudrer de farine.","Ajouter le concentré, 60 cl d’eau, le thym et le laurier. Couvrir et cuire 45 min.","Ajouter les carottes, les navets et les pommes de terre en morceaux, cuire 35 min.","Ajouter les petits pois 10 min avant la fin. Rectifier l’assaisonnement."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-aux-champignons-et-creme-de-riz' and is_seed and steps = '["Dorer le poulet en morceaux dans l’huile, réserver.","Faire revenir l’oignon, l’ail et les champignons 8 min.","Déglacer au vin blanc, ajouter la crème de riz et le poulet. Mijoter 15 min.","Cuire le riz et servir parsemé de persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'colombo-de-porc' and is_seed and steps = '["Mélanger le porc en cubes avec la moitié de la poudre de colombo, l’ail et le jus de citron vert (30 min si possible).","Faire revenir les oignons dans l’huile, ajouter la viande et la dorer.","Ajouter le reste de colombo, le thym et 50 cl d’eau. Cuire 30 min à couvert.","Ajouter les pommes de terre et les courgettes en morceaux, cuire 25 min. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'potee-au-chou-et-saucisse-de-morteau' and is_seed and steps = '["Blanchir le chou coupé en quartiers 5 min à l’eau bouillante, égoutter.","Faire revenir les lardons et l’oignon dans une grande cocotte.","Ajouter le chou, les carottes, la saucisse piquée, le bouillon, le laurier, le thym et 1 L d’eau. Cuire 45 min à couvert.","Ajouter les pommes de terre et cuire 25 min. Couper la saucisse en rondelles pour servir."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pot-au-feu' and is_seed and steps = '["Mettre la viande dans une grande marmite, couvrir d’eau froide, porter à ébullition et écumer.","Ajouter l’oignon, le bouillon, le laurier, le thym, le sel et le poivre. Cuire 2 h à petits frémissements.","Ajouter les carottes, les poireaux, les navets et le céleri en tronçons, cuire 40 min.","Ajouter les pommes de terre et cuire 25 min. Servir avec de la moutarde ; garder le bouillon pour une soupe."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'mafe-de-poulet' and is_seed and steps = '["Faire dorer le poulet dans l’huile, ajouter les oignons et l’ail.","Ajouter les tomates, le concentré, le bouillon et 50 cl d’eau. Cuire 15 min.","Délayer le beurre de cacahuète dans un peu de sauce et l’incorporer.","Ajouter la patate douce et les carottes en morceaux, le paprika et le piment. Cuire 35 min à feu doux en remuant.","Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-a-la-provencale' and is_seed and steps = '["Dorer le poulet dans 2 cs d’huile, réserver.","Faire revenir l’oignon et l’ail, ajouter les tomates en dés et les courgettes en demi-rondelles.","Déglacer au vin blanc, remettre le poulet, ajouter les herbes. Couvrir et cuire 30 min.","Ajouter les olives 5 min avant la fin. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'carbonade-flamande' and is_seed and steps = '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, saupoudrer de farine et de cassonade.","Remettre la viande, verser la bière, le vinaigre, ajouter thym et laurier.","Tartiner la moutarde à la surface, couvrir et mijoter 2 h 30 à feu très doux.","Servir avec des pommes de terre vapeur."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-au-poulet-pesto-et-tomates-cerises' and is_seed and steps = '["Cuire les pâtes al dente.","Faire dorer le poulet en dés et les courgettes en petits dés dans l’huile 8 min.","Ajouter les tomates cerises coupées en deux, cuire 2 min.","Mélanger avec les pâtes et le pesto, parsemer de parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-courgettes-au-boeuf-hache' and is_seed and steps = '["Couper les courgettes en rondelles et les faire revenir 10 min dans 1 cs d’huile. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates et les herbes, cuire 10 min.","Alterner courgettes et viande dans le plat, couvrir d’emmental.","Gratiner 25 min. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'moussaka-sans-lactose' and is_seed and steps = '["Couper les aubergines et les pommes de terre en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates, le paprika et la cannelle, cuire 15 min.","Béchamel : 3 cs d’huile, la farine puis le lait. Hors du feu, ajouter l’œuf battu.","Monter : pommes de terre, aubergines, viande, aubergines, béchamel, parmesan.","Cuire 30 min à 180 °C. Laisser reposer 10 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-au-citron-et-au-thym-boulgour' and is_seed and steps = '["Préchauffer le four à 200 °C. Mélanger le poulet avec le jus d’un citron, l’ail écrasé, le thym, 2 cs d’huile, sel et poivre.","Disposer dans un plat avec les courgettes en morceaux, les oignons en quartiers et le second citron en rondelles.","Rôtir 40 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon, 12 min. Servir avec le jus de cuisson."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'saucisses-a-la-tomate-et-polenta' and is_seed and steps = '["Dorer les saucisses coupées en tronçons dans 1 cs d’huile.","Ajouter l’oignon et l’ail, puis les tomates et les herbes. Mijoter 20 min.","Cuire les haricots verts à la vapeur.","Cuire la polenta dans 1 L d’eau salée en remuant 5 min, ajouter le reste d’huile et le parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'dinde-au-curry-et-patate-douce' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les épices.","Ajouter la dinde en cubes et la dorer 5 min.","Ajouter la patate douce en dés, le lait de coco et 10 cl d’eau. Saler et cuire 20 min.","Ajouter les épinards 2 min avant la fin. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'wok-de-boeuf-aux-legumes-et-nouilles' and is_seed and steps = '["Cuire les nouilles selon le paquet, les égoutter et les huiler légèrement.","Saisir le bœuf 2 min à feu très vif dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, le gingembre et les légumes 6 min.","Ajouter les nouilles, le bœuf, la sauce soja et le miel. Sauter 2 min et finir avec l’huile de sésame."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cassoulet-express' and is_seed and steps = '["Préchauffer le four à 180 °C. Dorer les saucisses en tronçons et les cuisses de canard dans leur graisse.","Faire revenir l’oignon, l’ail et les carottes en dés dans la même cocotte.","Ajouter les haricots égouttés, les tomates, le paprika, le thym, le laurier et 20 cl d’eau. Remettre les viandes (canard effiloché).","Saupoudrer de chapelure et enfourner 35 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'parmentier-de-patate-douce-au-poulet' and is_seed and steps = '["Cuire les patates douces et les pommes de terre en morceaux 20 min à l’eau. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le poulet en petits dés, ajouter les épinards et cuire 5 min.","Écraser les légumes avec le lait, l’huile, la muscade, le sel et le poivre.","Mettre le poulet dans le plat, couvrir de purée et d’emmental. Gratiner 20 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gnocchis-poeles-saucisse-et-epinards' and is_seed and steps = '["Retirer la peau des saucisses et faire dorer la chair émiettée dans une grande poêle.","Ajouter l’huile et les gnocchis, les faire dorer 8 min en remuant.","Ajouter l’ail, les tomates cerises et les épinards, cuire 3 min jusqu’à ce que les épinards tombent.","Poivrer et parsemer de parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-au-chorizo-et-a-la-tomate' and is_seed and steps = '["Faire revenir le chorizo en rondelles à sec 3 min, puis l’oignon et l’ail dans l’huile.","Ajouter les tomates et mijoter 12 min.","Ajouter les épinards et les laisser tomber 2 min.","Mélanger avec les pâtes cuites al dente et parsemer de parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'riz-au-poulet-et-chorizo' and is_seed and steps = '["Dorer le poulet en morceaux dans l’huile, puis le chorizo en rondelles. Réserver.","Faire revenir l’oignon et l’ail, ajouter le paprika, le riz et les tomates.","Verser 70 cl de bouillon chaud, remettre le poulet et le chorizo, cuire 18 min à couvert.","Ajouter les petits pois, cuire 5 min et servir avec le citron."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'goulash-de-boeuf' and is_seed and steps = '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, ajouter l’ail, le paprika et le cumin, remuer 1 min sans laisser brûler.","Remettre la viande, ajouter le concentré, les tomates, le bouillon, le laurier et 60 cl d’eau. Couvrir et mijoter 1 h 15.","Ajouter les carottes et les pommes de terre en morceaux, cuire 40 min. Encore meilleur réchauffé."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'poulet-au-paprika-et-creme-de-riz' and is_seed and steps = '["Dorer le poulet dans l’huile, réserver.","Faire revenir les oignons 8 min, ajouter l’ail et le paprika.","Ajouter les tomates, le bouillon et 20 cl d’eau, remettre le poulet. Couvrir et cuire 25 min.","Ajouter la crème de riz, réduire 5 min. Servir avec le riz et le persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'curry-de-crevettes-au-lait-de-coco' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter le curry.","Ajouter les tomates et le lait de coco, saler et mijoter 10 min.","Ajouter les crevettes décongelées et les épinards, chauffer 4 min (pas plus, elles durciraient).","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'parmentier-de-colin' and is_seed and steps = '["Cuire les pommes de terre 20 min à l’eau salée. Pocher le colin 8 min dans le lait frémissant, l’égoutter en gardant le lait.","Faire fondre les poireaux émincés dans 1 cs d’huile 10 min.","Écraser les pommes de terre avec le lait de cuisson, le reste d’huile, la muscade, le sel et le poivre.","Émietter le poisson avec le jus de citron, le mélanger aux poireaux et étaler dans le plat. Couvrir de purée et d’emmental.","Gratiner 20 min à 200 °C."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'saumon-au-four-pommes-de-terre-et-haricots-verts' and is_seed and steps = '["Préchauffer le four à 200 °C. Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile, le paprika, les herbes et le sel.","Rôtir 20 min.","Ajouter les haricots verts, les pavés de saumon, l’ail et les rondelles de citron, arroser du reste d’huile.","Cuire encore 15 min. Poivrer au moment de servir."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-au-thon-et-a-la-tomate' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile.","Ajouter les tomates et l’origan, mijoter 15 min.","Ajouter le thon émietté et les olives, chauffer 2 min.","Mélanger avec les pâtes cuites al dente et servir avec le parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'quiche-thon-tomate-et-moutarde' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer le moule, piquer la pâte et la badigeonner de moutarde.","Répartir le thon émietté.","Battre les œufs avec le lait, la crème de riz, le sel et le poivre, verser sur le thon.","Disposer les rondelles de tomate et l’emmental. Cuire 40 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'colin-a-la-provencale-et-riz' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates et les courgettes en dés et les herbes. Cuire 15 min.","Poser les filets de colin sur la sauce, saler, couvrir et cuire 8 min.","Ajouter les olives et le basilic.","Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cabillaud-au-lait-de-coco-et-gingembre' and is_seed and steps = '["Faire revenir l’oignon, l’ail, le gingembre râpé et les carottes en fins bâtonnets 5 min.","Ajouter le curcuma et le lait de coco, saler et porter à frémissement.","Déposer le cabillaud en gros morceaux, couvrir et cuire 8 min.","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'paella-express-aux-crevettes-et-colin' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates en dés et cuire 5 min.","Ajouter le riz, le paprika et le curcuma, remuer 2 min, puis verser 80 cl de bouillon chaud.","Cuire 15 min sans remuer. Ajouter le colin en morceaux et les petits pois, cuire 8 min.","Ajouter les crevettes, couvrir et laisser reposer 5 min. Servir avec des quartiers de citron."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tajine-de-poisson-aux-pommes-de-terre' and is_seed and steps = '["Préparer la marinade : coriandre hachée, ail, cumin, paprika, curcuma, jus de citron, huile et sel. Y enrober le poisson.","Disposer dans une cocotte les pommes de terre en rondelles, les carottes, puis les tomates.","Ajouter 15 cl d’eau, couvrir et cuire 20 min.","Poser le poisson et les olives dessus, napper du reste de marinade, cuire 12 min à couvert."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'saumon-teriyaki-et-nouilles-sautees' and is_seed and steps = '["Mélanger sauce soja, miel, gingembre et ail râpés.","Cuire le saumon en cubes 4 min dans 1 cs d’huile, ajouter la moitié de la sauce et laquer 1 min. Réserver.","Cuire les nouilles. Faire sauter les légumes 6 min dans le reste d’huile.","Ajouter les nouilles et le reste de sauce, puis le saumon et l’huile de sésame."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'lasagnes-saumon-et-epinards' and is_seed and steps = '["Faire dégeler et égoutter les épinards, les faire revenir avec l’ail. Couper le saumon en dés.","Béchamel : chauffer l’huile, ajouter la farine, puis le lait en fouettant. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, saumon et béchamel sur 3 couches.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-poisson-aux-poireaux' and is_seed and steps = '["Cuire les pommes de terre en rondelles 10 min à l’eau. Préchauffer le four à 200 °C.","Faire fondre les poireaux émincés dans l’huile 10 min.","Délayer la Maïzena dans le lait, ajouter la crème de riz et faire épaissir 2 min. Assaisonner.","Dans le plat : pommes de terre, poireaux, poisson en morceaux, puis la sauce et le comté.","Cuire 25 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'galettes-de-thon-et-pommes-de-terre' and is_seed and steps = '["Cuire les pommes de terre 20 min à l’eau et les écraser.","Mélanger avec le thon, les œufs, l’oignon et le persil hachés, le zeste du citron, le paprika, le sel et le poivre.","Former 12 galettes et les passer dans la chapelure.","Les dorer 3 min par face dans l’huile. Servir avec les haricots verts et le citron. Se réchauffent au four ou à la poêle."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'spaghetti-aux-sardines-et-citron' and is_seed and steps = '["Dorer la chapelure à sec dans une poêle, réserver.","Cuire les spaghetti.","Faire revenir l’ail et le piment dans l’huile, ajouter les tomates cerises puis les sardines émiettées.","Mélanger avec les pâtes, le zeste et le jus du citron et le persil. Parsemer de chapelure dorée."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'riz-frit-aux-crevettes' and is_seed and steps = '["Cuire le riz à l’avance et le laisser refroidir.","Brouiller les œufs dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, les carottes en petits dés et les petits pois 6 min.","Ajouter le riz et le reste d’huile, sauter 4 min, puis les crevettes, les œufs, la sauce soja et l’huile de sésame."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'chaudree-de-poisson-au-mais' and is_seed and steps = '["Faire revenir le poireau et la carotte en dés dans l’huile 5 min.","Ajouter les pommes de terre en cubes, le bouillon, le paprika, le thym et 50 cl d’eau. Cuire 15 min.","Ajouter le lait, le maïs égoutté et le colin en morceaux. Cuire 8 min à frémissement.","Écraser grossièrement quelques pommes de terre pour épaissir, ajouter la ciboulette. Se transporte bien en bocal ou en thermos."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-au-saumon-et-creme-de-riz' and is_seed and steps = '["Cuire les tagliatelles.","Faire revenir l’échalote dans l’huile, ajouter le saumon en dés et le cuire 3 min.","Ajouter la crème de riz, le zeste du citron et les épinards. Chauffer 2 min.","Mélanger avec les pâtes, ajouter un filet de jus de citron et la ciboulette."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'saumon-en-papillote-et-boulgour-aux-legumes' and is_seed and steps = '["Préchauffer le four à 200 °C.","Répartir les courgettes en fins rubans et les tomates cerises sur 4 feuilles de papier cuisson, poser les pavés, ajouter citron, huile, sel et poivre. Fermer.","Cuire 20 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon. Servir avec le basilic."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cabillaud-a-la-tomate-et-aux-pois-chiches' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les tomates et les pois chiches égouttés, mijoter 12 min.","Ajouter les épinards, puis poser le cabillaud en morceaux. Couvrir et cuire 8 min.","Arroser de jus de citron."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-courgettes-au-thon' and is_seed and steps = '["Faire revenir les courgettes en rondelles avec l’ail dans l’huile 10 min. Préchauffer le four à 180 °C.","Battre les œufs avec la crème de riz, la moitié de l’emmental, les herbes, le sel et le poivre.","Mélanger courgettes et thon émietté dans le plat, verser l’appareil et le reste d’emmental.","Cuire 30 min. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'boulettes-de-poisson-sauce-tomate-et-semoule' and is_seed and steps = '["Mixer le colin décongelé et bien égoutté avec l’œuf, la chapelure, la moitié du persil, l’ail, le zeste du citron, le sel et le poivre.","Former des boulettes et les dorer dans 2 cs d’huile.","Ajouter le coulis et le cumin, mijoter 15 min.","Préparer la semoule avec le reste d’huile, servir avec le persil et un trait de citron."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'couscous-de-poisson' and is_seed and steps = '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1 L d’eau. Saler.","Ajouter les carottes et les navets, cuire 15 min, puis les courgettes et les pois chiches, 10 min.","Déposer le poisson en gros morceaux dans le bouillon et cuire 8 min à frémissement.","Préparer la semoule avec le reste d’huile, servir avec la coriandre."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'wok-de-crevettes-aux-legumes-et-riz' and is_seed and steps = '["Cuire le riz.","Faire sauter l’ail, le gingembre et les légumes 6 min à feu vif.","Ajouter les crevettes, la sauce soja et le miel, sauter 2 min.","Ajouter le jus de citron vert et les cacahuètes concassées."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'bol-de-boulgour-au-saumon-epinards-et-citron' and is_seed and steps = '["Cuire le boulgour 12 min dans 2 fois son volume d’eau salée.","Cuire le saumon 4 min par face dans 1 cs d’huile, l’effeuiller.","Faire tomber les épinards avec l’ail 2 min, ajouter les pois chiches.","Mélanger le tout avec le jus du citron, la sauce soja et le reste d’huile. Se mange chaud ou froid."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cabillaud-au-paprika-fume-et-pommes-de-terre-roties' and is_seed and steps = '["Préchauffer le four à 200 °C. Mélanger les pommes de terre en quartiers et l’oignon avec 3 cs d’huile, la moitié du paprika et le sel.","Rôtir 25 min.","Ajouter les tomates cerises et le cabillaud, badigeonné du reste d’huile, de l’ail écrasé et du reste de paprika.","Cuire 12 à 15 min. Servir avec le citron et le persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'curry-de-pois-chiches-et-epinards' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter les tomates, le lait de coco et les épinards. Saler et cuire 10 min.","Ajouter les pois chiches égouttés et mijoter 10 min.","Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'dahl-de-lentilles-corail' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile avec les épices.","Ajouter les lentilles rincées, les tomates, le lait de coco et 50 cl d’eau. Saler.","Cuire 20 min en remuant, jusqu’à ce que les lentilles soient fondantes.","Ajouter les épinards et le jus de citron. Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'chili-sin-carne' and is_seed and steps = '["Faire revenir les oignons, l’ail et la carotte râpée dans l’huile.","Ajouter les épices, les lentilles rincées, les tomates et 50 cl d’eau. Cuire 25 min.","Ajouter les haricots rouges et le maïs égouttés, cuire 10 min.","Servir avec le riz."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'lasagnes-aux-legumes-du-soleil' and is_seed and steps = '["Faire revenir l’oignon, l’ail, les courgettes et les aubergines en dés dans 2 cs d’huile 15 min. Ajouter le coulis.","Béchamel : 4 cs d’huile, la farine, puis le lait en fouettant. Assaisonner.","Préchauffer le four à 180 °C. Alterner lasagnes, légumes et béchamel sur 3 couches.","Finir par la béchamel, la mozzarella et le parmesan. Cuire 40 min. Ajouter le basilic."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-dauphinois-et-salade-de-lentilles' and is_seed and steps = '["Préchauffer le four à 160 °C. Couper les pommes de terre en fines rondelles.","Les cuire 10 min dans le lait avec l’ail, la muscade, le sel et le poivre.","Verser dans le plat frotté d’ail, ajouter la crème de riz et le comté. Cuire 50 min.","Cuire les lentilles 25 min, les assaisonner avec l’échalote, la moutarde, le vinaigre et l’huile."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'quiche-aux-poireaux-et-au-chevre' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte.","Faire fondre les poireaux émincés dans l’huile 12 min.","Battre les œufs avec le lait, la crème de riz, la muscade, le sel et le poivre.","Étaler les poireaux sur la pâte, verser l’appareil et disposer les rondelles de chèvre. Cuire 40 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'minestrone' and is_seed and steps = '["Faire revenir le poireau, le céleri, les carottes et l’ail dans l’huile 5 min.","Ajouter les tomates, le bouillon et 1,2 L d’eau. Cuire 15 min.","Ajouter les courgettes, les haricots blancs et les pâtes, cuire 12 min.","Servir avec une cuillère de pesto et du parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les carottes en rondelles, les lentilles, le bouillon et 1,2 L d’eau. Cuire 20 min.","Mixer avec le lait de coco et le jus de citron.","Servir avec la coriandre. Se transporte en thermos."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'ratatouille-oeufs-et-semoule' and is_seed and steps = '["Couper tous les légumes en dés.","Faire revenir les aubergines dans 3 cs d’huile 10 min, ajouter oignons, ail et courgettes, puis tomates et herbes.","Saler, couvrir et mijoter 30 min.","Creuser 4 puits, y casser les œufs, couvrir et cuire 8 min. Servir avec la semoule."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'moussaka-vegetarienne-aux-lentilles' and is_seed and steps = '["Couper les aubergines en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Cuire les lentilles 20 min. Faire revenir l’oignon et l’ail, ajouter tomates, lentilles et cannelle, cuire 10 min.","Béchamel : 3 cs d’huile, la farine, puis le lait. Hors du feu, ajouter l’œuf.","Monter : aubergines, lentilles, aubergines, béchamel et feta émiettée. Cuire 30 min à 180 °C."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-alla-norma-aubergines-tomate-mozzarella' and is_seed and steps = '["Couper les aubergines en dés et les faire dorer 15 min dans 3 cs d’huile.","Ajouter l’ail, le piment et les tomates, saler et mijoter 15 min.","Cuire les pâtes al dente et les mélanger à la sauce.","Ajouter la mozzarella en dés, le basilic et le parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gnocchis-gratines-tomate-mozzarella' and is_seed and steps = '["Préchauffer le four à 200 °C.","Faire revenir l’ail dans l’huile, ajouter le coulis et l’origan, cuire 5 min.","Mélanger la sauce avec les gnocchis crus et les épinards dans le plat.","Couvrir de mozzarella et de parmesan, cuire 20 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tortilla-de-patatas' and is_seed and steps = '["Couper les pommes de terre en fines lamelles et les oignons en fines tranches.","Les cuire 20 min à feu doux dans l’huile, sans les dorer. Égoutter.","Battre les œufs avec le paprika, saler, poivrer, ajouter les pommes de terre et laisser reposer 5 min.","Cuire dans une poêle huilée 8 min, retourner avec une assiette et cuire 4 min.","Servir avec les haricots verts. Excellente froide en boîte à lunch."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'frittata-de-courgettes-a-la-feta-et-boulgour' and is_seed and steps = '["Préchauffer le four à 180 °C. Faire revenir l’oignon et les courgettes en dés dans 2 cs d’huile 10 min.","Battre les œufs avec la menthe, le sel et le poivre, ajouter les légumes et la feta émiettée.","Verser dans un moule huilé et cuire 20 min au four.","Cuire le boulgour et le mélanger avec les tomates en dés et le reste d’huile."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'couscous-aux-legumes-et-pois-chiches' and is_seed and steps = '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1,2 L d’eau. Saler.","Ajouter les carottes, les navets et la courge en morceaux, cuire 25 min.","Ajouter les courgettes, les pois chiches et les raisins, cuire 15 min.","Préparer la semoule avec le reste d’huile. Servir le bouillon à part."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tajine-de-legumes-aux-abricots' and is_seed and steps = '["Faire revenir les oignons et l’ail dans 2 cs d’huile avec les épices.","Ajouter la patate douce et les carottes en morceaux, 40 cl d’eau, saler. Cuire 20 min à couvert.","Ajouter les pois chiches, les abricots coupés et le miel. Cuire 15 min.","Servir avec la semoule et la coriandre."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-chou-fleur-et-pommes-de-terre' and is_seed and steps = '["Cuire le chou-fleur en fleurettes et les pommes de terre en morceaux 12 min à la vapeur. Préchauffer le four à 200 °C.","Béchamel : huile et farine, puis le lait en fouettant. Hors du feu, ajouter les œufs et la moitié du comté.","Mettre les légumes dans le plat, napper de béchamel et couvrir du reste de comté.","Gratiner 25 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-au-pesto-haricots-verts-et-pommes-de-terre' and is_seed and steps = '["Cuire les pommes de terre en petits dés 5 min dans une grande casserole d’eau salée.","Ajouter les pâtes et les haricots verts, et cuire le temps indiqué sur le paquet.","Égoutter en gardant une louche d’eau, mélanger avec le pesto, l’huile et un peu d’eau.","Ajouter les tomates cerises et le parmesan."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'falafels-au-four-et-semoule-aux-herbes' and is_seed and steps = '["Préchauffer le four à 200 °C. Mixer les pois chiches égouttés avec l’oignon, l’ail, les herbes, le cumin, le paprika, la farine et le sel.","Former des boulettes, les huiler (2 cs) et les cuire 25 min en les retournant à mi-cuisson.","Préparer la semoule, ajouter les tomates en dés, le jus du citron et le reste d’huile.","Servir les falafels sur la semoule."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'wok-de-tofu-brocoli-et-nouilles' and is_seed and steps = '["Couper le tofu en cubes, l’enrober de Maïzena et le dorer dans 2 cs d’huile. Réserver.","Cuire les nouilles.","Faire sauter l’ail, le gingembre, le brocoli en fleurettes et les carottes 6 min.","Ajouter les nouilles, le tofu, la sauce soja, le miel, puis l’huile de sésame et les cacahuètes."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'riz-saute-au-tofu-et-legumes' and is_seed and steps = '["Cuire le riz à l’avance et le laisser refroidir.","Dorer le tofu en dés avec le cinq-épices dans 1 cs d’huile.","Faire sauter l’oignon, les carottes et les petits pois, puis le riz avec le reste d’huile.","Ajouter les œufs battus, remuer jusqu’à ce qu’ils prennent, puis le tofu et la sauce soja."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'parmentier-vegetarien-aux-lentilles' and is_seed and steps = '["Cuire les lentilles 25 min et les pommes de terre 20 min. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail, les carottes râpées et les champignons hachés dans 1 cs d’huile.","Ajouter les lentilles, le concentré et le thym, cuire 5 min.","Écraser les pommes de terre avec le lait et le reste d’huile. Monter le parmentier, couvrir d’emmental et gratiner 20 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'pates-aux-champignons-et-creme-de-riz' and is_seed and steps = '["Faire dorer les champignons émincés dans l’huile à feu vif, ajouter échalotes et ail.","Ajouter la crème de riz, saler, poivrer et réduire 3 min.","Mélanger avec les tagliatelles cuites, le parmesan et le persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'polenta-cremeuse-et-poelee-de-champignons' and is_seed and steps = '["Faire dorer les champignons avec l’ail et le thym dans 2 cs d’huile.","Porter le lait et 50 cl d’eau à ébullition, verser la polenta en pluie et cuire 5 min en remuant.","Ajouter le parmesan et le reste d’huile.","Cuire les œufs 6 min (mollets). Servir polenta, champignons, œuf et persil."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour' and is_seed and steps = '["Préchauffer le four à 210 °C. Mélanger le chou-fleur en fleurettes, les pois chiches, l’oignon et les épices avec 3 cs d’huile.","Rôtir 30 min sur une plaque.","Cuire le boulgour, l’assaisonner avec le jus du citron et le reste d’huile.","Servir avec le persil et la feta émiettée."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'lentilles-mijotees-aux-carottes' and is_seed and steps = '["Faire revenir l’oignon, l’ail, le céleri et les carottes dans l’huile.","Ajouter les lentilles, les tomates, le bouillon, le laurier, le thym et 80 cl d’eau. Cuire 30 min.","Cuire les œufs durs 10 min.","Ajouter la moutarde aux lentilles et servir avec les œufs coupés en deux."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'lasagnes-epinards-et-chevre' and is_seed and steps = '["Faire revenir les épinards dégelés et égouttés avec l’ail dans 1 cs d’huile.","Béchamel : 4 cs d’huile, la farine, puis le lait. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, chèvre émietté et béchamel.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'tarte-a-la-tomate-moutarde-et-lentilles' and is_seed and steps = '["Préchauffer le four à 200 °C. Foncer le moule et tartiner la pâte de moutarde.","Parsemer de comté, puis disposer les tomates en rondelles. Ajouter les herbes, 1 cs d’huile, sel et poivre.","Cuire 35 min.","Cuire les lentilles 25 min et les assaisonner avec l’échalote, le vinaigre et le reste d’huile."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'butternut-rotie-boulgour-et-feta' and is_seed and steps = '["Préchauffer le four à 200 °C. Couper la butternut en cubes et l’oignon en quartiers.","Mélanger avec 3 cs d’huile, le cumin, le paprika, le miel, le sel et le poivre. Rôtir 35 min.","Cuire le boulgour 12 min.","Mélanger boulgour, légumes rôtis et épinards, ajouter la feta et le reste d’huile."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'cassoulet-vegetarien' and is_seed and steps = '["Préchauffer le four à 180 °C. Faire revenir l’oignon, le poireau, l’ail, les carottes et les champignons dans 2 cs d’huile.","Ajouter les haricots égouttés, les tomates, le bouillon, le thym, le laurier et 20 cl d’eau.","Verser dans un plat, couvrir de chapelure mélangée au reste d’huile.","Cuire 35 min jusqu’à ce que le dessus soit doré."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'bol-de-boulgour-pois-chiches-rotis-et-legumes' and is_seed and steps = '["Préchauffer le four à 200 °C. Rôtir les pois chiches et la patate douce en dés avec 2 cs d’huile, le cumin et le paprika 30 min.","Cuire le boulgour 12 min.","Préparer la sauce : jus de citron, sauce soja et reste d’huile.","Assembler boulgour, légumes rôtis, carottes râpées et épinards. Napper de sauce. Se mange chaud ou froid."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'gratin-de-patates-douces-et-epinards' and is_seed and steps = '["Préchauffer le four à 180 °C. Couper les patates douces en fines rondelles.","Faire revenir les épinards dégelés avec l’ail dans l’huile.","Battre les œufs avec la crème de riz, la muscade, le sel et le poivre.","Alterner patates douces et épinards dans le plat, verser la crème, ajouter le chèvre. Cuire 45 min."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'quiche-sans-pate-au-brocoli' and is_seed and steps = '["Préchauffer le four à 180 °C. Cuire le brocoli en fleurettes 5 min à la vapeur.","Battre les œufs avec la farine, puis le lait, la muscade, le sel, le poivre et l’emmental.","Ajouter le brocoli et l’oignon émincé revenu dans l’huile, verser dans un moule.","Cuire 35 min. Servir avec les pommes de terre cuites à la vapeur."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'curry-de-legumes-d-hiver-au-lait-de-coco' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter la patate douce en dés, les lentilles, le lait de coco et 40 cl d’eau. Saler et cuire 10 min.","Ajouter le chou-fleur en petites fleurettes et cuire 15 min.","Servir avec le riz et la coriandre."]'::jsonb);
delete from recipe_ingredients where recipe_id in (select id from recipes where slug = 'ragout-de-pois-chiches-et-epinards-au-paprika-fume' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter le paprika et le cumin.","Ajouter les pommes de terre en petits dés, les tomates et 30 cl d’eau. Saler et cuire 15 min.","Ajouter les pois chiches et les épinards, cuire 8 min.","Cuire les œufs durs 10 min. Servir le ragoût avec le riz et les œufs coupés en deux."]'::jsonb);

insert into ingredients (id, name, aisle, unit, price, pack_size, pack_label, is_staple, is_seasoning, plural_name, piece_singular, piece_plural, grams_per_cc, kcal, protein_g, carbs_g, fat_g, fiber_g, unit_weight, food_group) values
  ('poulet-filet', 'Filets de poulet', 'Boucherie et volaille', 'g', 11.5, 500, 'barquette de 500 g', false, false, null, null, null, null, 121, 23.5, 0, 2.9, 0, null, 'volaille'),
  ('poulet-cuisse', 'Cuisses de poulet', 'Boucherie et volaille', 'g', 6.5, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 140, 13.5, 0, 9.5, 0, null, 'volaille'),
  ('poulet-haut-cuisse', 'Hauts de cuisse de poulet', 'Boucherie et volaille', 'g', 8, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 150, 14, 0, 10.5, 0, null, 'volaille'),
  ('dinde-escalope', 'Escalopes de dinde', 'Boucherie et volaille', 'g', 12, 500, 'barquette de 500 g', false, false, null, null, null, null, 107, 24, 0, 1.2, 0, null, 'volaille'),
  ('boeuf-hache', 'Bœuf haché 5 %', 'Boucherie et volaille', 'g', 12.5, 500, 'barquette de 500 g', false, false, null, null, null, null, 125, 21, 0, 4.6, 0, null, 'viande-rouge'),
  ('boeuf-braiser', 'Bœuf à braiser (paleron, macreuse)', 'Boucherie et volaille', 'g', 15, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 150, 21, 0, 7.3, 0, null, 'viande-rouge'),
  ('boeuf-emince', 'Bœuf émincé', 'Boucherie et volaille', 'g', 17, 400, 'barquette de 400 g', false, false, null, null, null, null, 125, 22, 0, 4, 0, null, 'viande-rouge'),
  ('veau-blanquette', 'Veau pour blanquette', 'Boucherie et volaille', 'g', 17, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 160, 19, 0, 9.3, 0, null, 'viande-rouge'),
  ('agneau-epaule', 'Épaule d’agneau en morceaux', 'Boucherie et volaille', 'g', 16, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 200, 16, 0, 15, 0, null, 'viande-rouge'),
  ('porc-echine', 'Échine de porc', 'Boucherie et volaille', 'g', 9, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 210, 17.5, 0, 15.5, 0, null, 'porc'),
  ('porc-filet-mignon', 'Filet mignon de porc', 'Boucherie et volaille', 'g', 14, 500, 'pièce d’environ 500 g', false, false, null, null, null, null, 120, 21, 0, 4, 0, null, 'porc'),
  ('porc-emince', 'Émincé de porc', 'Boucherie et volaille', 'g', 10, 500, 'barquette de 500 g', false, false, null, null, null, null, 140, 21, 0, 6.2, 0, null, 'porc'),
  ('saucisse-toulouse', 'Saucisses de Toulouse', 'Boucherie et volaille', 'g', 9, 600, 'barquette de 6 (600 g)', false, false, null, null, null, null, 270, 15, 1, 23, 0, null, 'charcuterie'),
  ('saucisse-morteau', 'Saucisse de Morteau', 'Boucherie et volaille', 'g', 15, 350, 'pièce de 350 g', false, false, null, null, null, null, 300, 15, 1, 26.5, 0, null, 'charcuterie'),
  ('lardons', 'Lardons fumés', 'Boucherie et volaille', 'g', 11, 200, 'barquette de 2 × 100 g', false, false, null, null, null, null, 260, 15, 0.5, 22, 0, null, 'charcuterie'),
  ('chorizo', 'Chorizo doux', 'Boucherie et volaille', 'g', 15, 250, 'pièce de 250 g', false, false, null, null, null, null, 450, 23, 2, 39, 0, null, 'charcuterie'),
  ('jambon-blanc', 'Jambon blanc', 'Boucherie et volaille', 'g', 14, 240, 'paquet de 6 tranches (240 g)', false, false, null, null, null, null, 115, 20, 1, 3.5, 0, null, 'charcuterie'),
  ('canard-confit', 'Cuisses de canard confites', 'Boucherie et volaille', 'piece', 3.5, 4, 'boîte de 4 cuisses', false, false, 'Cuisses de canard confites', 'cuisse', 'cuisses', null, 230, 19, 0, 17, 0, 200, 'volaille'),
  ('poulet-pilon', 'Pilons de poulet', 'Boucherie et volaille', 'g', 6.5, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 135, 14, 0, 8.8, 0, null, 'volaille'),
  ('canard-magret', 'Magret de canard', 'Boucherie et volaille', 'g', 22, 400, 'pièce d’environ 400 g', false, false, null, null, null, null, 250, 18.5, 0, 19.5, 0, null, 'volaille'),
  ('lapin-cuisse', 'Cuisses de lapin', 'Boucherie et volaille', 'g', 14, 600, 'barquette de 4 cuisses (600 g)', false, false, null, null, null, null, 115, 16, 0, 5.5, 0, null, 'volaille'),
  ('boeuf-hache-15', 'Bœuf haché 15 %', 'Boucherie et volaille', 'g', 10.5, 500, 'barquette de 500 g', false, false, null, null, null, null, 215, 18, 0, 15.5, 0, null, 'viande-rouge'),
  ('boeuf-joue', 'Joues de bœuf', 'Boucherie et volaille', 'g', 16, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 140, 20.5, 0, 6.5, 0, null, 'viande-rouge'),
  ('boeuf-steak', 'Pavés de bœuf (rumsteck)', 'Boucherie et volaille', 'g', 24, 500, 'barquette de 4 pavés (500 g)', false, false, null, null, null, null, 130, 22, 0, 4.5, 0, null, 'viande-rouge'),
  ('agneau-hache', 'Agneau haché', 'Boucherie et volaille', 'g', 17, 400, 'barquette de 400 g', false, false, null, null, null, null, 230, 17, 0, 18, 0, null, 'viande-rouge'),
  ('porc-cote', 'Côtes de porc', 'Boucherie et volaille', 'g', 9.5, 800, 'barquette de 4 (800 g)', false, false, null, null, null, null, 165, 16, 0, 11, 0, null, 'porc'),
  ('porc-travers', 'Travers de porc', 'Boucherie et volaille', 'g', 9, 1000, 'barquette de 1 kg', false, false, null, null, null, null, 215, 13.5, 0, 18, 0, null, 'porc'),
  ('chair-saucisse', 'Chair à saucisse', 'Boucherie et volaille', 'g', 10, 400, 'barquette de 400 g', false, false, null, null, null, null, 285, 15, 1, 24.5, 0, null, 'charcuterie'),
  ('merguez', 'Merguez', 'Boucherie et volaille', 'g', 11, 400, 'barquette de 8 (400 g)', false, false, null, null, null, null, 290, 15.5, 1.5, 24.5, 0, null, 'charcuterie'),
  ('jambon-cru', 'Jambon cru', 'Boucherie et volaille', 'g', 26, 120, 'paquet de 6 tranches (120 g)', false, false, null, null, null, null, 245, 27, 0.5, 15, 0, null, 'charcuterie'),
  ('colin', 'Filets de colin d’Alaska (surgelés)', 'Surgelés', 'g', 9, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 80, 18, 0, 0.9, 0, null, 'poisson-maigre'),
  ('cabillaud', 'Dos de cabillaud (surgelé)', 'Surgelés', 'g', 17, 600, 'sachet de 600 g', false, false, null, null, null, null, 82, 18.5, 0, 0.7, 0, null, 'poisson-maigre'),
  ('saumon', 'Pavés de saumon (surgelés)', 'Surgelés', 'g', 19, 500, 'sachet de 4 pavés (500 g)', false, false, null, null, null, null, 200, 20, 0, 13.5, 0, null, 'poisson-gras'),
  ('crevettes', 'Crevettes décortiquées cuites (surgelées)', 'Surgelés', 'g', 18, 400, 'sachet de 400 g', false, false, null, null, null, null, 95, 21, 0, 1.2, 0, null, 'fruits-de-mer'),
  ('thon-boite', 'Thon au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 140 g égouttés', false, false, null, 'boîte', 'boîtes', null, 110, 26, 0, 1, 0, 140, 'poisson-maigre'),
  ('sardines-boite', 'Sardines à l’huile d’olive', 'Conserves et bocaux', 'piece', 1.6, 1, 'boîte de 135 g', false, false, null, 'boîte', 'boîtes', null, 210, 24, 0, 12.5, 0, 100, 'poisson-gras'),
  ('lieu-noir', 'Filets de lieu noir (surgelés)', 'Surgelés', 'g', 10, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 82, 18.5, 0, 0.9, 0, null, 'poisson-maigre'),
  ('merlu', 'Filets de merlu (surgelés)', 'Surgelés', 'g', 12, 800, 'sachet de 800 g', false, false, null, null, null, null, 85, 17.5, 0, 1.6, 0, null, 'poisson-maigre'),
  ('haddock', 'Haddock (églefin fumé)', 'Poissonnerie', 'g', 24, 250, 'barquette de 250 g', false, false, null, null, null, null, 100, 23, 0, 0.8, 0, null, 'poisson-maigre'),
  ('saumon-fume', 'Saumon fumé', 'Poissonnerie', 'g', 35, 120, 'paquet de 4 tranches (120 g)', false, false, null, null, null, null, 180, 22, 0.5, 10, 0, null, 'poisson-gras'),
  ('truite', 'Pavés de truite', 'Poissonnerie', 'g', 24, 250, 'barquette de 2 pavés (250 g)', false, false, null, null, null, null, 150, 20, 0, 7.8, 0, null, 'poisson-gras'),
  ('maquereau', 'Filets de maquereau frais', 'Poissonnerie', 'g', 15, 400, 'barquette de 4 filets (400 g)', false, false, null, null, null, null, 200, 18.5, 0, 14, 0, null, 'poisson-gras'),
  ('crevettes-crues', 'Crevettes crues décortiquées (surgelées)', 'Surgelés', 'g', 20, 400, 'sachet de 400 g', false, false, null, null, null, null, 80, 18, 0.5, 0.8, 0, null, 'fruits-de-mer'),
  ('moules', 'Moules de bouchot', 'Poissonnerie', 'g', 5.5, 1000, 'filet de 1 kg', false, false, null, null, null, null, 30, 4.5, 1.2, 0.8, 0, null, 'fruits-de-mer'),
  ('encornet', 'Anneaux d’encornet (surgelés)', 'Surgelés', 'g', 12, 500, 'sachet de 500 g', false, false, null, null, null, null, 80, 16, 1.5, 1.2, 0, null, 'fruits-de-mer'),
  ('maquereau-boite', 'Filets de maquereau au naturel', 'Conserves et bocaux', 'piece', 2.2, 1, 'boîte de 169 g', false, false, null, 'boîte', 'boîtes', null, 190, 20, 1, 12, 0, 120, 'poisson-gras'),
  ('oignon', 'Oignon', 'Fruits et légumes', 'piece', 0.2, 8, 'filet de 1 kg', false, false, 'Oignons', null, null, null, 40, 1.2, 7, 0.2, 1.7, 120, 'legume'),
  ('oignon-rouge', 'Oignon rouge', 'Fruits et légumes', 'piece', 0.3, 4, 'filet de 500 g', false, false, 'Oignons rouges', null, null, null, 40, 1.2, 7.5, 0.2, 1.7, 120, 'legume'),
  ('echalote', 'Échalote', 'Fruits et légumes', 'piece', 0.2, 12, 'filet de 500 g', false, false, 'Échalotes', null, null, null, 70, 2.5, 14, 0.1, 3, 30, 'legume'),
  ('oignon-nouveau', 'Oignon nouveau (cébette)', 'Fruits et légumes', 'piece', 0.4, 5, 'botte de 5', false, false, 'Oignons nouveaux', null, null, null, 30, 1.5, 5, 0.2, 2, 100, 'legume'),
  ('ail', 'Ail', 'Fruits et légumes', 'piece', 0.07, 30, 'filet de 3 têtes', false, false, null, 'gousse', 'gousses', null, 130, 6, 27, 0.5, 2, 5, 'condiment'),
  ('gingembre', 'Gingembre frais', 'Fruits et légumes', 'g', 8, null, 'au poids', false, false, null, null, null, null, 70, 1.8, 15, 0.8, 2, null, 'condiment'),
  ('citronnelle', 'Citronnelle', 'Fruits et légumes', 'piece', 0.8, 1, 'tige', false, false, null, 'tige', 'tiges', null, 30, 1, 6, 0.3, 2, 20, 'herbe'),
  ('carotte', 'Carottes', 'Fruits et légumes', 'g', 1.4, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 36, 0.8, 7.6, 0.2, 2.7, null, 'legume'),
  ('pomme-de-terre', 'Pommes de terre', 'Fruits et légumes', 'g', 1.4, 2500, 'filet de 2,5 kg', false, false, null, null, null, null, 80, 2, 17, 0.1, 1.8, null, 'feculent'),
  ('patate-douce', 'Patates douces', 'Fruits et légumes', 'g', 3, null, 'au poids', false, false, null, null, null, null, 86, 1.6, 20, 0.1, 3, null, 'feculent'),
  ('courgette', 'Courgettes', 'Fruits et légumes', 'g', 2.8, null, 'au poids', false, false, null, null, null, null, 17, 1.2, 2.5, 0.3, 1.1, null, 'legume'),
  ('aubergine', 'Aubergines', 'Fruits et légumes', 'g', 3.5, null, 'au poids', false, false, null, null, null, null, 22, 1, 3.5, 0.2, 2.8, null, 'legume'),
  ('tomate', 'Tomates', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null, 20, 0.9, 3, 0.2, 1.2, null, 'legume'),
  ('tomate-cerise', 'Tomates cerises', 'Fruits et légumes', 'g', 7, 250, 'barquette de 250 g', false, false, null, null, null, null, 22, 0.9, 3.3, 0.2, 1.3, null, 'legume'),
  ('champignon', 'Champignons de Paris', 'Fruits et légumes', 'g', 5, 500, 'barquette de 500 g', false, false, null, null, null, null, 22, 3, 0.5, 0.3, 1.5, null, 'legume'),
  ('brocoli', 'Brocoli', 'Fruits et légumes', 'g', 3.2, null, 'au poids', false, false, null, null, null, null, 34, 2.8, 4, 0.4, 2.6, null, 'legume'),
  ('chou-fleur', 'Chou-fleur', 'Fruits et légumes', 'piece', 2.5, 1, 'pièce', false, false, 'Choux-fleurs', null, null, null, 25, 2, 3, 0.3, 2, 700, 'legume'),
  ('chou-vert', 'Chou vert frisé', 'Fruits et légumes', 'piece', 2.2, 1, 'pièce', false, false, 'Choux verts', null, null, null, 30, 2, 4, 0.3, 2.5, 900, 'legume'),
  ('chou-rouge', 'Chou rouge', 'Fruits et légumes', 'piece', 1.8, 1, 'pièce', false, false, 'Choux rouges', null, null, null, 30, 1.5, 5, 0.2, 2.5, 1000, 'legume'),
  ('chou-chinois', 'Chou chinois', 'Fruits et légumes', 'piece', 2, 1, 'pièce', false, false, 'Choux chinois', null, null, null, 15, 1.2, 2, 0.2, 1.2, 800, 'legume'),
  ('pak-choi', 'Pak choï', 'Fruits et légumes', 'piece', 1.2, 1, 'pièce', false, false, 'Pak choïs', null, null, null, 13, 1.5, 1.2, 0.2, 1, 200, 'legume'),
  ('poireau', 'Poireau', 'Fruits et légumes', 'piece', 0.8, 3, 'botte de 3', false, false, 'Poireaux', null, null, null, 30, 1.5, 4.5, 0.3, 2, 200, 'legume'),
  ('butternut', 'Courge butternut', 'Fruits et légumes', 'g', 2.2, null, 'au poids', false, false, null, null, null, null, 45, 1, 10, 0.1, 2, null, 'legume'),
  ('potimarron', 'Potimarron', 'Fruits et légumes', 'g', 2.6, null, 'au poids', false, false, null, null, null, null, 40, 1, 8, 0.2, 2.5, null, 'legume'),
  ('navet', 'Navets', 'Fruits et légumes', 'g', 2.5, null, 'au poids', false, false, null, null, null, null, 20, 0.9, 3.5, 0.1, 2, null, 'legume'),
  ('panais', 'Panais', 'Fruits et légumes', 'g', 3.5, null, 'au poids', false, false, null, null, null, null, 75, 1.2, 18, 0.3, 4.5, null, 'legume'),
  ('celeri-rave', 'Céleri-rave', 'Fruits et légumes', 'g', 3, null, 'au poids', false, false, null, null, null, null, 30, 1.2, 3, 0.3, 4, null, 'legume'),
  ('topinambour', 'Topinambours', 'Fruits et légumes', 'g', 4.5, null, 'au poids', false, false, null, null, null, null, 56, 2, 10, 0.1, 2, null, 'legume'),
  ('betterave', 'Betteraves cuites', 'Fruits et légumes', 'g', 3, 500, 'sachet de 500 g', false, false, null, null, null, null, 40, 1.5, 7.5, 0.1, 2, null, 'legume'),
  ('blettes', 'Blettes', 'Fruits et légumes', 'g', 4.5, null, 'au poids', false, false, null, null, null, null, 20, 1.8, 2, 0.2, 1.5, null, 'legume'),
  ('asperge', 'Asperges vertes', 'Fruits et légumes', 'g', 12, 500, 'botte de 500 g', false, false, null, null, null, null, 25, 2.2, 2, 0.2, 2, null, 'legume'),
  ('radis', 'Radis', 'Fruits et légumes', 'piece', 1.3, 1, 'botte', false, false, null, 'botte', 'bottes', null, 15, 0.8, 2, 0.1, 1.5, 200, 'legume'),
  ('concombre', 'Concombre', 'Fruits et légumes', 'piece', 0.9, 1, 'pièce', false, false, 'Concombres', null, null, null, 13, 0.6, 2, 0.1, 0.7, 350, 'legume'),
  ('salade', 'Salade (laitue, batavia)', 'Fruits et légumes', 'piece', 1.1, 1, 'pièce', false, false, 'Salades', null, null, null, 15, 1.3, 1.5, 0.2, 1.3, 300, 'legume'),
  ('roquette', 'Roquette', 'Fruits et légumes', 'g', 13, 125, 'sachet de 125 g', false, false, null, null, null, null, 25, 2.6, 2, 0.7, 1.6, null, 'legume'),
  ('germes-soja', 'Pousses de soja (haricot mungo)', 'Fruits et légumes', 'g', 6, 250, 'barquette de 250 g', false, false, null, null, null, null, 30, 3, 3, 0.2, 1.2, null, 'legume'),
  ('avocat', 'Avocat', 'Fruits et légumes', 'piece', 1, 1, 'pièce', false, false, 'Avocats', null, null, null, 170, 2, 1.5, 17, 5, 150, 'fruit'),
  ('mangue', 'Mangue', 'Fruits et légumes', 'piece', 1.8, 1, 'pièce', false, false, 'Mangues', null, null, null, 65, 0.6, 14, 0.4, 1.7, 300, 'fruit'),
  ('ananas', 'Ananas', 'Fruits et légumes', 'piece', 2.5, 1, 'pièce', false, false, 'Ananas', null, null, null, 53, 0.5, 12, 0.1, 1.4, 800, 'fruit'),
  ('celeri', 'Céleri branche', 'Fruits et légumes', 'piece', 0.25, 8, 'pied de céleri', false, false, null, 'branche', 'branches', null, 15, 0.7, 2, 0.2, 1.6, 40, 'legume'),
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
  ('poelee-asiatique', 'Mélange de légumes pour wok (surgelé)', 'Surgelés', 'g', 3.5, 750, 'sachet de 750 g', false, false, null, null, null, null, 35, 2, 5, 0.3, 2, null, 'legume'),
  ('chou-bruxelles', 'Choux de Bruxelles (surgelés)', 'Surgelés', 'g', 3.5, 1000, 'sachet de 1 kg', false, false, null, null, null, null, 43, 3.4, 5, 0.3, 3.8, null, 'legume'),
  ('feves', 'Fèves pelées (surgelées)', 'Surgelés', 'g', 6, 600, 'sachet de 600 g', false, false, null, null, null, null, 70, 6, 8, 0.6, 5, null, 'legumineuse'),
  ('edamame', 'Edamame écossés (surgelés)', 'Surgelés', 'g', 9, 400, 'sachet de 400 g', false, false, null, null, null, null, 120, 11, 9, 5, 5, null, 'soja'),
  ('oeuf', 'Œuf', 'Crèmerie et fromages', 'piece', 0.32, 6, 'boîte de 6', false, false, 'Œufs', null, null, null, 140, 12.5, 0.3, 10, 0, 55, 'oeuf'),
  ('lait-sans-lactose', 'Lait sans lactose', 'Crèmerie et fromages', 'ml', 1.2, 1000, 'brique de 1 L', false, false, null, null, null, null, 46, 3.2, 4.7, 1.5, 0, null, 'laitier'),
  ('creme-riz', 'Crème de riz (cuisine)', 'Crèmerie et fromages', 'ml', 8, 200, 'brique de 20 cl', false, false, null, null, null, null, 120, 0.5, 6, 10.5, 0.2, null, 'matiere-grasse'),
  ('soja-nature', 'Yaourt au soja nature', 'Crèmerie et fromages', 'g', 4.5, 400, 'pot de 400 g', false, false, null, null, null, null, 50, 4, 2.5, 2.3, 1, null, 'soja'),
  ('emmental', 'Emmental râpé', 'Crèmerie et fromages', 'g', 10, 200, 'sachet de 200 g', false, false, null, null, null, null, 380, 28, 0, 29, 0, null, 'fromage'),
  ('parmesan', 'Parmesan râpé', 'Crèmerie et fromages', 'g', 22, 100, 'sachet de 100 g', false, false, null, null, null, null, 400, 34, 0, 29, 0, null, 'fromage'),
  ('comte', 'Comté râpé', 'Crèmerie et fromages', 'g', 19, 150, 'sachet de 150 g', false, false, null, null, null, null, 410, 28, 0, 33, 0, null, 'fromage'),
  ('mozzarella', 'Mozzarella', 'Crèmerie et fromages', 'g', 8, 125, 'boule de 125 g', false, false, null, null, null, null, 250, 18, 1, 19, 0, null, 'fromage'),
  ('feta', 'Feta', 'Crèmerie et fromages', 'g', 12, 200, 'bloc de 200 g', false, false, null, null, null, null, 270, 16, 1, 22, 0, null, 'fromage'),
  ('chevre', 'Bûche de chèvre', 'Crèmerie et fromages', 'g', 12, 180, 'bûche de 180 g', false, false, null, null, null, null, 300, 18, 1, 25, 0, null, 'fromage'),
  ('reblochon', 'Reblochon', 'Crèmerie et fromages', 'g', 15, 450, 'pièce de 450 g', false, false, null, null, null, null, 330, 20, 0, 28, 0, null, 'fromage'),
  ('halloumi', 'Halloumi', 'Crèmerie et fromages', 'g', 18, 225, 'bloc de 225 g', false, false, null, null, null, null, 320, 22, 2, 25, 0, null, 'fromage'),
  ('cheddar', 'Cheddar', 'Crèmerie et fromages', 'g', 15, 200, 'bloc de 200 g', false, false, null, null, null, null, 400, 25, 0.5, 33, 0, null, 'fromage'),
  ('bleu', 'Bleu d’Auvergne', 'Crèmerie et fromages', 'g', 15, 150, 'portion de 150 g', false, false, null, null, null, null, 350, 20, 0.5, 29.5, 0, null, 'fromage'),
  ('raclette', 'Fromage à raclette', 'Crèmerie et fromages', 'g', 16, 400, 'barquette de 400 g', false, false, null, null, null, null, 350, 23, 0.5, 28, 0, null, 'fromage'),
  ('tofu', 'Tofu nature ferme', 'Crèmerie et fromages', 'g', 8, 400, 'paquet de 2 × 200 g', false, false, null, null, null, null, 130, 13, 1.5, 8, 1, null, 'soja'),
  ('tofu-fume', 'Tofu fumé', 'Crèmerie et fromages', 'g', 12, 200, 'paquet de 200 g', false, false, null, null, null, null, 160, 16, 2, 9.5, 1, null, 'soja'),
  ('tempeh', 'Tempeh', 'Crèmerie et fromages', 'g', 25, 200, 'paquet de 200 g', false, false, null, null, null, null, 190, 19, 9, 10.8, 5, null, 'soja'),
  ('pate-brisee', 'Pâte brisée (sans beurre)', 'Crèmerie et fromages', 'piece', 1.4, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null, 400, 6, 42, 23, 2, 230, 'feculent'),
  ('pate-feuilletee', 'Pâte feuilletée (sans beurre)', 'Crèmerie et fromages', 'piece', 1.5, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null, 400, 5.5, 37, 25, 2, 230, 'feculent'),
  ('pate-pizza', 'Pâte à pizza', 'Crèmerie et fromages', 'piece', 2, 1, 'rouleau', false, false, null, 'rouleau', 'rouleaux', null, 280, 7, 47, 6, 2, 260, 'feculent'),
  ('tortilla', 'Tortillas de blé', 'Épicerie salée', 'piece', 0.3, 8, 'paquet de 8', false, false, 'Tortillas de blé', 'tortilla', 'tortillas', null, 300, 8, 50, 7, 3, 40, 'feculent'),
  ('pain-pita', 'Pains pita', 'Épicerie salée', 'piece', 0.35, 6, 'paquet de 6', false, false, null, 'pain', 'pains', null, 270, 9, 55, 1.2, 2.5, 70, 'feculent'),
  ('pain-burger', 'Pains à burger nature', 'Épicerie salée', 'piece', 0.45, 4, 'paquet de 4', false, false, null, 'pain', 'pains', null, 270, 9, 49, 4.5, 2.5, 75, 'feculent'),
  ('pain-campagne', 'Pain de campagne', 'Épicerie salée', 'g', 5, 500, 'boule de 500 g', false, false, null, null, null, null, 250, 9, 48, 1.5, 4, null, 'feculent'),
  ('galette-sarrasin', 'Galettes de sarrasin', 'Crèmerie et fromages', 'piece', 0.4, 6, 'paquet de 6', false, false, null, 'galette', 'galettes', null, 200, 6, 40, 1.5, 4, 50, 'cereale-complete'),
  ('pates', 'Pâtes courtes (penne, fusilli…)', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12.5, 71, 1.5, 3, null, 'feculent'),
  ('pates-completes', 'Pâtes complètes', 'Épicerie salée', 'g', 2.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 350, 13, 64, 2.5, 8, null, 'cereale-complete'),
  ('orzo', 'Orzo (pâtes en forme de riz)', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12, 72, 1.5, 3, null, 'feculent'),
  ('spaghetti', 'Spaghetti', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12.5, 71, 1.5, 3, null, 'feculent'),
  ('tagliatelles', 'Tagliatelles', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null, 370, 14, 69, 3.5, 3, null, 'feculent'),
  ('coquillettes', 'Coquillettes', 'Épicerie salée', 'g', 1.8, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12.5, 71, 1.5, 3, null, 'feculent'),
  ('lasagnes', 'Feuilles de lasagnes', 'Épicerie salée', 'g', 3.2, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 12.5, 71, 1.5, 3, null, 'feculent'),
  ('nouilles', 'Nouilles chinoises aux œufs', 'Épicerie salée', 'g', 5, 250, 'paquet de 250 g', false, false, null, null, null, null, 370, 13, 70, 3, 3, null, 'feculent'),
  ('nouilles-riz', 'Nouilles de riz', 'Épicerie salée', 'g', 6, 400, 'paquet de 400 g', false, false, null, null, null, null, 360, 6, 82, 0.6, 1.5, null, 'feculent'),
  ('udon', 'Nouilles udon précuites', 'Épicerie salée', 'g', 8, 600, 'paquet de 3 × 200 g', false, false, null, null, null, null, 130, 3.5, 27, 0.5, 1, null, 'feculent'),
  ('soba', 'Nouilles soba (sarrasin)', 'Épicerie salée', 'g', 10, 300, 'paquet de 300 g', false, false, null, null, null, null, 340, 13, 68, 2, 4, null, 'cereale-complete'),
  ('gnocchi', 'Gnocchis', 'Épicerie salée', 'g', 4, 500, 'paquet de 500 g', false, false, null, null, null, null, 150, 3.5, 32, 0.5, 2, null, 'feculent'),
  ('riz', 'Riz basmati', 'Épicerie salée', 'g', 3, 1000, 'paquet de 1 kg', false, false, null, null, null, null, 355, 8, 78, 1, 1.3, null, 'feculent'),
  ('riz-complet', 'Riz complet', 'Épicerie salée', 'g', 3.5, 1000, 'paquet de 1 kg', false, false, null, null, null, null, 350, 8, 72, 2.5, 4, null, 'cereale-complete'),
  ('riz-rond', 'Riz rond (paella)', 'Épicerie salée', 'g', 4, 500, 'paquet de 500 g', false, false, null, null, null, null, 355, 7, 79, 0.6, 1, null, 'feculent'),
  ('semoule', 'Semoule moyenne', 'Épicerie salée', 'g', 1.8, 1000, 'paquet de 1 kg', false, false, null, null, null, null, 360, 12, 72, 1.5, 3.5, null, 'feculent'),
  ('semoule-complete', 'Semoule complète', 'Épicerie salée', 'g', 3.2, 500, 'paquet de 500 g', false, false, null, null, null, null, 345, 12.5, 62, 2.2, 9, null, 'cereale-complete'),
  ('boulgour', 'Boulgour', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, null, 350, 12, 70, 1.7, 8, null, 'cereale-complete'),
  ('sarrasin', 'Sarrasin décortiqué (kasha)', 'Épicerie salée', 'g', 6, 500, 'paquet de 500 g', false, false, null, null, null, null, 345, 13, 68, 3.4, 10, null, 'cereale-complete'),
  ('orge', 'Orge perlé', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 350, 10, 73, 1.2, 15, null, 'cereale-complete'),
  ('epeautre', 'Petit épeautre', 'Épicerie salée', 'g', 7, 500, 'paquet de 500 g', false, false, null, null, null, null, 340, 13, 66, 2.5, 9, null, 'cereale-complete'),
  ('polenta', 'Polenta précuite', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 360, 8, 78, 1.5, 3, null, 'feculent'),
  ('lentilles-vertes', 'Lentilles vertes', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 330, 24, 48, 1.5, 15, null, 'legumineuse'),
  ('lentilles-corail', 'Lentilles corail', 'Épicerie salée', 'g', 4.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 340, 25, 50, 2, 11, null, 'legumineuse'),
  ('lentilles-boite', 'Lentilles cuites', 'Conserves et bocaux', 'piece', 1.3, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 115, 8.5, 15, 0.6, 7.5, 265, 'legumineuse'),
  ('pois-casses', 'Pois cassés', 'Épicerie salée', 'g', 3.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 340, 23, 50, 1.5, 15, null, 'legumineuse'),
  ('flocons-avoine', 'Flocons d’avoine', 'Épicerie salée', 'g', 2.5, 500, 'paquet de 500 g', false, false, null, null, null, null, 370, 13, 58, 7, 10, null, 'cereale-complete'),
  ('farine-pois-chiche', 'Farine de pois chiche', 'Épicerie salée', 'g', 6, 500, 'paquet de 500 g', false, false, null, null, null, null, 360, 22, 50, 6, 11, null, 'legumineuse'),
  ('pois-chiches', 'Pois chiches', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 140, 8, 18, 2.6, 6.5, 265, 'legumineuse'),
  ('haricots-rouges', 'Haricots rouges', 'Conserves et bocaux', 'piece', 0.95, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 110, 8, 14, 0.5, 7, 250, 'legumineuse'),
  ('haricots-blancs', 'Haricots blancs', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 105, 7, 14, 0.5, 7, 250, 'legumineuse'),
  ('haricots-noirs', 'Haricots noirs', 'Conserves et bocaux', 'piece', 1.3, 1, 'boîte de 400 g (250 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 130, 8.5, 17, 0.5, 7, 250, 'legumineuse'),
  ('flageolets', 'Flageolets', 'Conserves et bocaux', 'piece', 1.2, 1, 'boîte de 400 g (265 g égouttés)', false, false, null, 'boîte', 'boîtes', null, 100, 7, 13, 0.7, 6, 265, 'legumineuse'),
  ('mais', 'Maïs doux', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 285 g', false, false, null, 'boîte', 'boîtes', null, 95, 3, 16, 1.5, 3, 285, 'feculent'),
  ('tomates-concassees', 'Tomates concassées', 'Conserves et bocaux', 'piece', 1, 1, 'boîte de 400 g', false, false, null, 'boîte', 'boîtes', null, 25, 1.2, 3.5, 0.3, 1.3, 400, 'legume'),
  ('coulis-tomate', 'Coulis de tomate (passata)', 'Conserves et bocaux', 'g', 2.6, 500, 'bocal de 500 g', false, false, null, null, null, null, 35, 1.5, 6, 0.2, 1.5, null, 'legume'),
  ('concentre-tomate', 'Concentré de tomate', 'Conserves et bocaux', 'g', 7, 140, 'boîte de 140 g', false, false, null, null, null, null, 85, 4.5, 14, 0.5, 4, null, 'legume'),
  ('choucroute', 'Choucroute cuite nature', 'Conserves et bocaux', 'g', 4.5, 800, 'sachet de 800 g', false, false, null, null, null, null, 25, 1.5, 1.5, 0.5, 3, null, 'legume'),
  ('tomates-sechees', 'Tomates séchées à l’huile', 'Conserves et bocaux', 'g', 22, 180, 'bocal (180 g égouttés)', false, false, null, null, null, null, 210, 5, 14, 14, 5, null, 'legume'),
  ('lait-coco', 'Lait de coco', 'Conserves et bocaux', 'ml', 4, 400, 'boîte de 40 cl', false, false, null, null, null, null, 180, 2, 3, 18, 0, null, 'matiere-grasse'),
  ('olives-vertes', 'Olives vertes dénoyautées', 'Conserves et bocaux', 'g', 11, 150, 'bocal de 150 g', false, false, null, null, null, null, 145, 1, 0.5, 15, 3, null, 'matiere-grasse'),
  ('olives-noires', 'Olives noires dénoyautées', 'Conserves et bocaux', 'g', 11, 150, 'bocal de 150 g', false, false, null, null, null, null, 170, 1, 1, 17, 3, null, 'matiere-grasse'),
  ('capres', 'Câpres', 'Conserves et bocaux', 'g', 20, 90, 'bocal de 90 g égouttés', false, false, null, null, null, 4, 25, 2.5, 2, 0.8, 3, null, 'condiment'),
  ('pesto', 'Pesto au basilic', 'Conserves et bocaux', 'g', 13, 190, 'pot de 190 g', false, false, null, null, null, null, 450, 5, 5, 45, 1.5, null, 'matiere-grasse'),
  ('beurre-cacahuete', 'Beurre de cacahuète', 'Épicerie salée', 'g', 9, 350, 'pot de 350 g', false, false, null, null, null, null, 600, 25, 14, 50, 6, null, 'oleagineux'),
  ('tahini', 'Tahini (purée de sésame)', 'Épicerie salée', 'g', 16, 250, 'pot de 250 g', false, false, null, null, null, 5, 600, 18, 10, 55, 9, null, 'oleagineux'),
  ('cacahuetes', 'Cacahuètes grillées non salées', 'Épicerie salée', 'g', 8, 200, 'sachet de 200 g', false, false, null, null, null, null, 590, 26, 12, 49, 8, null, 'oleagineux'),
  ('noix-cajou', 'Noix de cajou', 'Épicerie salée', 'g', 20, 200, 'sachet de 200 g', false, false, null, null, null, null, 590, 18, 27, 46, 3, null, 'oleagineux'),
  ('amandes', 'Amandes effilées', 'Épicerie salée', 'g', 20, 100, 'sachet de 100 g', false, false, null, null, null, null, 610, 21, 7, 52, 12, null, 'oleagineux'),
  ('noix', 'Cerneaux de noix', 'Épicerie salée', 'g', 22, 150, 'sachet de 150 g', false, false, null, null, null, null, 700, 15, 7, 65, 6, null, 'oleagineux'),
  ('graines-sesame', 'Graines de sésame', 'Épicerie salée', 'g', 12, 100, 'sachet de 100 g', false, false, null, null, null, 3, 600, 18, 12, 50, 12, null, 'oleagineux'),
  ('graines-courge', 'Graines de courge', 'Épicerie salée', 'g', 15, 200, 'sachet de 200 g', false, false, null, null, null, 3, 580, 30, 9, 48, 6, null, 'oleagineux'),
  ('abricots-secs', 'Abricots secs', 'Épicerie salée', 'g', 11, 250, 'sachet de 250 g', false, false, null, null, null, null, 270, 3.5, 60, 0.5, 7, null, 'fruit'),
  ('raisins-secs', 'Raisins secs', 'Épicerie salée', 'g', 8, 250, 'sachet de 250 g', false, false, null, null, null, null, 300, 3, 68, 0.5, 4, null, 'fruit'),
  ('pruneaux', 'Pruneaux dénoyautés', 'Épicerie salée', 'g', 10, 250, 'sachet de 250 g', false, false, null, null, null, null, 240, 2.5, 55, 0.5, 7, null, 'fruit'),
  ('vin-blanc', 'Vin blanc sec (cuisine)', 'Boissons', 'ml', 5, 750, 'bouteille de 75 cl', false, false, null, null, null, null, 70, 0.1, 1.5, 0, 0, null, 'boisson'),
  ('vin-rouge', 'Vin rouge (cuisine)', 'Boissons', 'ml', 5, 750, 'bouteille de 75 cl', false, false, null, null, null, null, 75, 0.1, 1, 0, 0, null, 'boisson'),
  ('biere', 'Bière brune', 'Boissons', 'ml', 4, 330, 'bouteille de 33 cl', false, false, null, null, null, null, 50, 0.4, 4, 0, 0, null, 'boisson'),
  ('cidre', 'Cidre brut', 'Boissons', 'ml', 3, 750, 'bouteille de 75 cl', false, false, null, null, null, null, 40, 0, 4, 0, 0, null, 'boisson'),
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
  ('colombo', 'Poudre de colombo', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('paprika', 'Paprika', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('paprika-fume', 'Paprika fumé', 'Épices et condiments', 'g', 40, 40, 'pot de 40 g', true, true, null, null, null, 2.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('piment-espelette', 'Piment d’Espelette', 'Épices et condiments', 'g', 120, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('coriandre-moulue', 'Coriandre moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('cardamome', 'Cardamome moulue', 'Épices et condiments', 'g', 70, 30, 'pot de 30 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('zaatar', 'Za’atar', 'Épices et condiments', 'g', 40, 50, 'pot de 50 g', true, true, null, null, null, 1.5, 300, 12, 45, 10, 25, null, 'epice'),
  ('sumac', 'Sumac', 'Épices et condiments', 'g', 40, 50, 'pot de 50 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('cannelle', 'Cannelle moulue', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('muscade', 'Noix de muscade moulue', 'Épices et condiments', 'g', 50, 30, 'pot de 30 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('cinq-epices', 'Cinq-épices', 'Épices et condiments', 'g', 35, 40, 'pot de 40 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('piment', 'Piment en flocons', 'Épices et condiments', 'g', 35, 30, 'pot de 30 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('gingembre-moulu', 'Gingembre moulu', 'Épices et condiments', 'g', 35, 30, 'pot de 30 g', true, true, null, null, null, 2, 300, 12, 45, 10, 25, null, 'epice'),
  ('herbes-provence', 'Herbes de Provence', 'Épices et condiments', 'g', 30, 40, 'pot de 40 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('thym', 'Thym séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('origan', 'Origan séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('romarin', 'Romarin séché', 'Épices et condiments', 'g', 30, 30, 'pot de 30 g', true, true, null, null, null, 1, 300, 12, 45, 10, 25, null, 'epice'),
  ('badiane', 'Badiane (anis étoilé)', 'Épices et condiments', 'piece', 0.15, 20, 'sachet', true, true, null, 'étoile', 'étoiles', null, 0, 0, 0, 0, 0, 1, 'epice'),
  ('laurier', 'Laurier', 'Épices et condiments', 'piece', 0.08, 20, 'sachet de feuilles', true, true, null, 'feuille', 'feuilles', null, 0, 0, 0, 0, 0, 0.2, 'epice'),
  ('bouillon', 'Bouillon cube (sans lactose)', 'Épices et condiments', 'piece', 0.18, 12, 'boîte de 12', true, false, null, 'cube', 'cubes', null, 250, 10, 25, 12, 0, 10, 'condiment'),
  ('sauce-soja', 'Sauce soja', 'Épices et condiments', 'ml', 7, 500, 'bouteille de 50 cl', true, true, null, null, null, null, 60, 8, 6, 0, 0, null, 'condiment'),
  ('sauce-poisson', 'Sauce poisson (nuoc-mâm)', 'Épices et condiments', 'ml', 8, 200, 'bouteille de 20 cl', true, true, null, null, null, null, 35, 5, 3, 0, 0, null, 'condiment'),
  ('sauce-hoisin', 'Sauce hoisin', 'Épices et condiments', 'g', 14, 250, 'bouteille de 250 g', true, false, null, null, null, 6, 220, 3, 44, 3, 2, null, 'condiment'),
  ('miso', 'Miso blanc', 'Épices et condiments', 'g', 22, 200, 'pot de 200 g', true, false, null, null, null, 6, 200, 12, 25, 6, 5, null, 'condiment'),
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
  ('cassonade', 'Sucre roux', 'Épices et condiments', 'g', 2.5, 750, 'paquet de 750 g', true, false, null, null, null, 4, 390, 0, 98, 0, 0, null, 'sucre'),
  ('farine', 'Farine de blé', 'Épices et condiments', 'g', 1, 1000, 'paquet de 1 kg', true, false, null, null, null, 3, 345, 10, 72, 1.2, 3, null, 'feculent'),
  ('maizena', 'Fécule de maïs (Maïzena)', 'Épices et condiments', 'g', 6, 400, 'boîte de 400 g', true, false, null, null, null, 3, 350, 0.3, 87, 0.1, 0.5, null, 'feculent'),
  ('chapelure', 'Chapelure', 'Épices et condiments', 'g', 4, 250, 'paquet de 250 g', true, false, null, null, null, 2.5, 370, 12, 72, 3, 4, null, 'feculent'),
  ('beurre-sans-lactose', 'Beurre doux sans lactose', 'Crèmerie et fromages', 'g', 14, 250, 'plaquette de 250 g', false, false, null, null, null, null, 740, 0.7, 0.6, 82, 0, null, 'matiere-grasse'),
  ('chocolat-noir', 'Chocolat noir pâtissier', 'Épicerie salée', 'g', 14, 200, 'tablette de 200 g', false, false, null, null, null, null, 540, 6, 45, 35, 10, null, 'sucre'),
  ('cacao', 'Cacao en poudre non sucré', 'Épicerie salée', 'g', 16, 250, 'boîte de 250 g', false, false, null, null, null, 2.5, 380, 20, 15, 21, 30, null, 'sucre'),
  ('poudre-amande', 'Poudre d’amande', 'Épicerie salée', 'g', 18, 125, 'sachet de 125 g', false, false, null, null, null, 3, 620, 21, 6, 52, 12, null, 'oleagineux'),
  ('noisettes', 'Noisettes en poudre', 'Épicerie salée', 'g', 20, 125, 'sachet de 125 g', false, false, null, null, null, 3, 650, 15, 7, 62, 10, null, 'oleagineux'),
  ('sucre-glace', 'Sucre glace', 'Épicerie salée', 'g', 3, 500, 'paquet de 500 g', false, false, null, null, null, 3, 400, 0, 100, 0, 0, null, 'sucre'),
  ('sucre-vanille', 'Sucre vanillé', 'Épicerie salée', 'piece', 0.15, 10, 'paquet de 10 sachets', false, false, null, 'sachet', 'sachets', null, 400, 0, 100, 0, 0, 7.5, 'sucre'),
  ('vanille-extrait', 'Extrait de vanille', 'Épicerie salée', 'ml', 60, 50, 'flacon de 5 cl', false, true, null, null, null, null, 100, 0, 10, 0, 0, null, 'condiment'),
  ('banane', 'Banane', 'Fruits et légumes', 'piece', 0.3, 1, 'pièce', false, false, 'Bananes', null, null, null, 90, 1, 20, 0.3, 2, 120, 'fruit'),
  ('poire', 'Poire', 'Fruits et légumes', 'piece', 0.5, 1, 'pièce', false, false, 'Poires', null, null, null, 55, 0.4, 12, 0.2, 3, 150, 'fruit'),
  ('orange', 'Orange', 'Fruits et légumes', 'piece', 0.45, 1, 'pièce', false, false, 'Oranges', null, null, null, 45, 0.9, 9, 0.2, 2, 150, 'fruit'),
  ('fruits-rouges', 'Fruits rouges (surgelés)', 'Surgelés', 'g', 8, 500, 'sachet de 500 g', false, false, null, null, null, null, 45, 1, 7, 0.4, 4, null, 'fruit'),
  ('levure', 'Levure chimique', 'Épices et condiments', 'g', 12, 66, 'paquet de 6 sachets', true, false, null, null, null, 4, 100, 0, 25, 0, 0, null, 'condiment')
on conflict (id) do update set kcal = excluded.kcal, protein_g = excluded.protein_g, carbs_g = excluded.carbs_g, fat_g = excluded.fat_g, fiber_g = excluded.fiber_g, unit_weight = excluded.unit_weight, food_group = excluded.food_group;

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-curry-et-lait-de-coco', 'recette', 'Poulet au curry et lait de coco', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Couper le poulet en cubes de 3 cm. Émincer finement l’oignon, hacher l’ail et râper le gingembre (une cuillère à café permet de retirer la peau facilement).","Mettre le riz à cuire : le rincer jusqu’à ce que l’eau soit claire, le couvrir de 1,5 fois son volume d’eau salée, cuire 12 min à couvert puis le laisser gonfler 5 min hors du feu.","Dans une sauteuse, faire fondre l’oignon 5 min dans l’huile à feu moyen. Ajouter l’ail, le gingembre, le curry et le curcuma et remuer 1 min : les épices doivent embaumer sans brûler.","Monter le feu, ajouter le poulet et le faire colorer 5 min en remuant.","Verser les tomates et le lait de coco, saler, porter à frémissement puis laisser mijoter 15 à 20 min à feu doux, à découvert, jusqu’à ce que la sauce nappe la cuillère.","Goûter et rectifier le sel. Servir sur le riz, parsemé de coriandre ciselée."]'::jsonb, 'Pour plus de légumes, ajouter 200 g d’épinards ou de petits pois 5 min avant la fin. Conservation : 3 jours au frigo, se congèle sans le riz.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cuisses-de-poulet-roties-pommes-de-terre-et-carottes', 'recette', 'Cuisses de poulet rôties, pommes de terre et carottes', 'viande', 'roti-four', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 50, 5, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Sortir le poulet du frigo 20 min avant. Préchauffer le four à 200 °C.","Couper les pommes de terre en quartiers (sans les éplucher si elles sont nouvelles), les carottes en tronçons de 4 cm et les oignons en quartiers.","Tout mettre dans un grand plat avec l’ail en chemise (gousses entières non épluchées), l’huile, le thym, la moitié du paprika, le sel et le poivre. Bien mélanger avec les mains.","Sécher la peau des cuisses avec du papier absorbant, les frotter avec le reste de paprika et une pincée de sel, puis les poser sur les légumes, peau vers le haut.","Enfourner 50 min en arrosant les légumes avec le jus à mi-cuisson. Le poulet est cuit quand le jus qui sort en piquant près de l’os est clair.","Laisser reposer 5 min hors du four. Presser les gousses d’ail confites sur les pommes de terre au moment de servir."]'::jsonb, 'Une peau bien sèche devient croustillante. Les restes de poulet s’effilochent pour une salade ou des wraps. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('blanquette-de-veau-a-la-creme-de-riz', 'recette', 'Blanquette de veau à la crème de riz', 'viande', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 20, 90, null, true, true, null, array[]::text[], '["Mettre la viande dans une cocotte et la couvrir d’eau froide. Porter à ébullition, laisser bouillir 2 min, puis égoutter et rincer la viande : la sauce sera plus claire.","Remettre la viande dans la cocotte rincée, couvrir de 1,5 L d’eau froide avec le bouillon, l’oignon coupé en quatre, le laurier et le thym. Porter à frémissement.","Ajouter les carottes en rondelles épaisses et cuire 1 h 15 à couvert, à tout petit feu : l’eau doit à peine frémir.","Ajouter les champignons coupés en quartiers et cuire encore 15 min. Pendant ce temps, cuire le riz.","Prélever 40 cl de bouillon dans une casserole. Délayer la Maïzena dans la crème de riz, verser dans le bouillon en fouettant et laisser épaissir 3 min à feu doux.","Hors du feu, ajouter le jus de citron, saler et poivrer. Égoutter la viande et les légumes, les napper de sauce et servir avec le riz."]'::jsonb, 'Garder le reste du bouillon : il fait une excellente base de soupe. Encore meilleure réchauffée. Conservation : 3 jours au frigo, se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-bourguignon', 'recette', 'Bœuf bourguignon', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 150, null, true, true, null, array['four']::text[], '["Couper la viande en cubes de 5 cm et l’éponger avec du papier absorbant. Faire dorer les lardons à sec dans une cocotte, les retirer.","Ajouter l’huile et saisir la viande à feu vif, en 2 ou 3 fois pour ne pas la faire bouillir, 4 à 5 min par fournée jusqu’à ce qu’elle soit bien brune. Remettre toute la viande et les lardons.","Saupoudrer de farine et remuer 2 min pour la cuire. Ajouter les oignons émincés, l’ail écrasé et les carottes en rondelles épaisses, cuire 3 min.","Verser le vin, 30 cl d’eau, le bouillon émietté, le thym et le laurier. Gratter le fond pour décoller les sucs. Porter à ébullition.","Couvrir et laisser mijoter 2 h 15 à feu très doux (ou au four à 150 °C). Ajouter les champignons coupés en quartiers pour les 20 dernières minutes.","Vérifier la cuisson : la viande doit se couper à la cuillère. Saler, poivrer, retirer le laurier.","Cuire les pommes de terre à la vapeur ou à l’eau salée 20 min et servir avec le bourguignon."]'::jsonb, 'Encore meilleur préparé la veille : le gras figé se retire facilement. En cocotte-minute, compter 50 min sous pression. Se congèle très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chili-con-carne', 'recette', 'Chili con carne', 'viande', 'chili', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Mettre le riz à cuire.","Faire revenir les oignons hachés 5 min dans l’huile dans une cocotte. Ajouter l’ail, le cumin, le paprika, le piment et l’origan et remuer 1 min.","Ajouter le bœuf haché et le cuire 6 à 8 min à feu vif en l’émiettant, jusqu’à ce qu’il ne soit plus rose.","Ajouter le concentré de tomate, remuer 1 min, puis les tomates concassées et 20 cl d’eau. Saler et laisser mijoter 20 min à feu doux.","Rincer et égoutter les haricots rouges et le maïs, les ajouter et cuire encore 10 min à découvert : la sauce doit être épaisse.","Goûter, ajuster le piment et le sel. Servir avec le riz."]'::jsonb, 'Un carré de chocolat noir ou 1 cc de cacao ajouté en fin de cuisson donne de la rondeur. Se congèle très bien. Encore meilleur le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('hachis-parmentier', 'recette', 'Hachis parmentier', 'viande', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four', 'mixeur']::text[], '["Éplucher les pommes de terre, les couper en morceaux égaux et les cuire 20 min dans l’eau salée froide portée à ébullition.","Pendant ce temps, faire revenir l’oignon haché et la carotte râpée 5 min dans 1 cs d’huile. Ajouter l’ail et le bœuf, cuire 6 min en émiettant.","Ajouter le concentré de tomate et 5 cl d’eau, saler, poivrer et laisser cuire 5 min.","Préchauffer le four à 200 °C. Égoutter les pommes de terre et les écraser avec le lait chaud, 1 cs d’huile, la muscade, du sel et du poivre (pas au mixeur, la purée deviendrait collante).","Étaler la viande dans le plat, couvrir de purée, lisser et tracer des stries à la fourchette. Parsemer d’emmental.","Enfourner 25 à 30 min, jusqu’à ce que le dessus soit bien doré."]'::jsonb, 'Ajouter une couche d’épinards ou de haricots verts entre la viande et la purée pour plus de légumes. Se congèle cuit ou cru.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lasagnes-a-la-bolognaise', 'recette', 'Lasagnes à la bolognaise', 'viande', 'lasagnes', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 30, 45, 10, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Bolognaise : faire revenir l’oignon, la carotte en petits dés et l’ail dans 2 cs d’huile 5 min. Ajouter le bœuf et le cuire 6 min en l’émiettant.","Ajouter le coulis, l’origan, 10 cl d’eau, le sel et le poivre. Laisser mijoter 20 min à feu doux : la sauce doit rester assez liquide, les pâtes vont l’absorber.","Béchamel : chauffer 3 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait petit à petit en fouettant. Cuire 5 min jusqu’à ce qu’elle nappe. Ajouter la muscade, le sel et le poivre.","Préchauffer le four à 180 °C. Étaler un peu de bolognaise au fond du plat, puis alterner feuilles de lasagnes, bolognaise et béchamel sur 3 ou 4 couches.","Finir par une couche de béchamel, parsemer d’emmental et de parmesan.","Cuire 40 à 45 min. Laisser reposer 10 min avant de couper : les parts se tiennent mieux."]'::jsonb, 'Se monte la veille et se cuit au dernier moment. Les parts cuites se congèlent une à une.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('spaghetti-bolognaise', 'recette', 'Spaghetti bolognaise', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Hacher finement l’oignon, la carotte et le céleri (c’est le « soffritto », la base du goût).","Les faire revenir 8 min à feu doux dans l’huile, ajouter l’ail 1 min.","Monter le feu, ajouter le bœuf et le cuire 6 min en l’émiettant jusqu’à ce qu’il soit doré.","Ajouter le concentré de tomate, remuer 1 min, puis le coulis, l’origan et 15 cl d’eau. Saler, poivrer et laisser mijoter 25 min à feu doux, couvercle entrouvert.","Cuire les spaghetti dans une grande casserole d’eau bien salée. Garder un verre d’eau de cuisson.","Mélanger les pâtes égouttées avec la sauce et un peu d’eau de cuisson. Servir avec le parmesan."]'::jsonb, 'Doubler la sauce et en congeler la moitié pour une soirée express. La sauce se garde 4 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tajine-de-poulet-aux-citrons-et-olives', 'recette', 'Tajine de poulet aux citrons et olives', 'viande', 'tajine', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 50, 30, true, true, null, array[]::text[], '["Mélanger le poulet avec l’ail râpé, toutes les épices, 1 cs d’huile et le sel. Laisser mariner 30 min si possible.","Faire dorer le poulet 8 min dans le reste d’huile dans une cocotte ou un tajine, sur toutes les faces.","Ajouter les oignons émincés et les faire fondre 5 min.","Verser 30 cl d’eau, ajouter le citron coupé en quartiers. Couvrir et laisser mijoter 35 min à feu doux.","Ajouter les olives et cuire encore 10 min à découvert pour que la sauce réduise.","Préparer la semoule : la couvrir du même volume d’eau bouillante salée avec un filet d’huile, attendre 5 min et l’égrainer à la fourchette.","Servir le tajine parsemé de coriandre, avec la semoule."]'::jsonb, 'Avec des citrons confits (à la place du citron frais), le goût est plus traditionnel : les ajouter avec les olives. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('couscous-au-poulet-et-aux-legumes', 'recette', 'Couscous au poulet et aux légumes', 'viande', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 50, null, true, true, null, array[]::text[], '["Dans un grand faitout, faire dorer le poulet 8 min dans 2 cs d’huile. Ajouter l’oignon émincé, les épices et le concentré de tomate et remuer 2 min.","Couvrir de 1,5 L d’eau, saler et porter à ébullition. Laisser cuire 20 min à couvert.","Ajouter les carottes et les navets coupés en gros tronçons, cuire 15 min.","Ajouter les courgettes en tronçons et les pois chiches égouttés, cuire encore 15 min : les légumes doivent être fondants mais entiers.","Préparer la semoule : la mélanger avec 1 cs d’huile, verser le même volume d’eau bouillante salée, couvrir 5 min et égrainer à la fourchette.","Servir la semoule avec le poulet, les légumes et beaucoup de bouillon."]'::jsonb, 'Servir avec de la harissa à part pour ceux qui aiment relevé. Le bouillon se congèle séparément.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('porc-au-caramel-et-riz', 'recette', 'Porc au caramel et riz', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Couper le porc en cubes de 3 cm. Émincer les oignons, hacher l’ail et râper le gingembre. Mettre le riz à cuire.","Caramel : faire fondre la cassonade avec 3 cs d’eau dans une cocotte à feu moyen, sans remuer, jusqu’à obtenir un caramel ambré (3 à 4 min). Attention, il brûle vite.","Ajouter aussitôt le porc (ça crépite), puis les oignons, l’ail et le gingembre. Remuer pour enrober.","Verser la sauce soja, la sauce poisson et 15 cl d’eau. Couvrir et laisser mijoter 25 min à feu doux, puis 5 min à découvert pour que la sauce devienne sirupeuse.","Cuire les haricots verts 8 min à l’eau bouillante salée, puis les faire sauter 2 min dans l’huile.","Poivrer généreusement le porc et servir avec le riz et les haricots."]'::jsonb, 'Plat vietnamien (thit kho). Un caramel trop foncé devient amer : mieux vaut l’arrêter un peu tôt. Encore meilleur réchauffé.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('porc-aux-pommes-et-a-la-moutarde-puree', 'recette', 'Porc aux pommes et à la moutarde, purée', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 40, null, true, true, null, array[]::text[], '["Éplucher les pommes de terre et les cuire 20 min à l’eau salée.","Couper le filet mignon en médaillons de 2 cm, saler et poivrer. Les saisir 2 min de chaque côté dans 1 cs d’huile, les réserver.","Dans la même poêle, faire dorer l’oignon émincé et les pommes coupées en quartiers 5 min avec 1 cs d’huile et le thym.","Déglacer au vin blanc, laisser réduire 2 min, puis ajouter la crème de riz et la moutarde. Remettre la viande et cuire 8 min à feu doux : elle doit rester rosée.","Écraser les pommes de terre avec le lait chaud et le reste d’huile, saler et poivrer.","Servir les médaillons nappés de sauce, avec les pommes et la purée."]'::jsonb, 'Choisir des pommes qui tiennent à la cuisson (Golden, Reine des reinettes). Le filet mignon se dessèche s’il cuit trop longtemps.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saucisses-aux-lentilles', 'recette', 'Saucisses aux lentilles', 'viande', 'mijote', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Rincer les lentilles. Couper les carottes en rondelles et émincer l’oignon.","Dans une cocotte, faire dorer les lardons et les saucisses piquées 8 min à sec. Retirer les saucisses.","Faire revenir l’oignon et l’ail 3 min dans le gras des lardons, ajouter les carottes et les lentilles et remuer.","Couvrir de 90 cl d’eau avec le bouillon, le laurier et le thym. Porter à ébullition puis cuire 20 min à feu doux.","Remettre les saucisses sur les lentilles et cuire encore 15 min, jusqu’à ce que les lentilles soient tendres. Ajouter un peu d’eau si elles boivent trop.","Hors du feu, ajouter la moutarde, poivrer et saler si besoin."]'::jsonb, 'Saler les lentilles seulement en fin de cuisson : elles cuisent plus vite. Se congèle très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tartiflette', 'recette', 'Tartiflette', 'viande', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre entières avec la peau 20 min à l’eau salée : elles doivent rester un peu fermes. Les éplucher et les couper en rondelles épaisses.","Préchauffer le four à 200 °C.","Faire dorer les lardons à sec 5 min, ajouter les oignons émincés et les faire fondre 8 min. Déglacer au vin blanc et laisser réduire 2 min.","Dans le plat, alterner pommes de terre et mélange oignons-lardons. Poivrer et verser la crème de riz.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut sur le dessus.","Enfourner 25 min, jusqu’à ce que le fromage soit fondu et doré. Servir avec une salade verte."]'::jsonb, 'Plat riche : une grande salade bien vinaigrée l’équilibre. Pas besoin de sel, les lardons et le fromage suffisent.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-pates-au-jambon', 'recette', 'Gratin de pâtes au jambon', 'viande', 'gratin', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les coquillettes 2 min de moins que sur le paquet, les égoutter.","Faire sauter les champignons émincés 6 min à feu vif dans 1 cs d’huile, saler.","Béchamel : chauffer 2 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait en fouettant. Cuire 5 min jusqu’à épaississement. Ajouter la muscade, le sel, le poivre et la moitié de l’emmental.","Mélanger les pâtes, le jambon en lanières, les champignons et la béchamel.","Verser dans le plat, parsemer du reste d’emmental.","Gratiner 20 min."]'::jsonb, 'Ajouter 200 g de petits pois ou de brocoli pour un plat plus complet. Se réchauffe bien avec un filet de lait.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quiche-lorraine-sans-creme', 'recette', 'Quiche lorraine sans crème', 'viande', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, 10, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte, la piquer à la fourchette et la mettre 10 min au frais.","Faire dorer les lardons 5 min à sec, les égoutter sur du papier absorbant.","Battre les œufs avec le lait, la crème de riz, la muscade et le poivre (pas de sel : les lardons suffisent).","Répartir les lardons et l’emmental sur la pâte, verser l’appareil.","Cuire 35 à 40 min : la quiche est cuite quand elle est dorée et ne tremble plus au centre.","Laisser tiédir 10 min avant de démouler. Servir avec une salade verte."]'::jsonb, 'Précuire la pâte seule 10 min évite un fond détrempé. Se mange chaude ou froide. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boulettes-de-boeuf-a-la-tomate-et-semoule', 'recette', 'Boulettes de bœuf à la tomate et semoule', 'viande', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, null, true, true, null, array[]::text[], '["Mélanger le bœuf avec l’œuf, la chapelure, la moitié de l’oignon et l’ail hachés, le persil, le paprika, le cumin, le sel et le poivre. Former 20 boulettes avec les mains mouillées.","Les faire dorer 6 min dans 2 cs d’huile dans une sauteuse, en les tournant. Réserver.","Faire revenir le reste d’oignon 3 min, ajouter les tomates et 10 cl d’eau. Cuire 5 min.","Ajouter les courgettes en dés et les boulettes, couvrir et laisser mijoter 15 min.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile, l’égrainer après 5 min.","Servir les boulettes et leur sauce sur la semoule."]'::jsonb, 'Les boulettes se congèlent crues. Pour des boulettes moelleuses, ne pas trop pétrir la viande.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-teriyaki-brocoli-et-riz', 'recette', 'Poulet teriyaki, brocoli et riz', 'viande', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Mettre le riz à cuire.","Sauce teriyaki : mélanger la sauce soja, le miel, l’ail et le gingembre râpés, la Maïzena et 5 cs d’eau.","Couper le poulet en morceaux et le faire dorer 6 min dans l’huile neutre à feu vif.","Verser la sauce et cuire 2 à 3 min en remuant : elle doit épaissir et laquer le poulet.","Cuire le brocoli en fleurettes 5 min à la vapeur ou à l’eau salée : il doit rester vert vif et croquant.","Servir le poulet sur le riz avec le brocoli, arroser d’huile de sésame."]'::jsonb, 'Avec des hauts de cuisse désossés, le poulet reste plus moelleux. Parsemer de graines de sésame si on en a.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('riz-cantonais-au-jambon-et-petits-pois', 'recette', 'Riz cantonais au jambon et petits pois', 'viande', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Idéalement, cuire le riz la veille et le garder au frigo : du riz froid saute sans coller. Sinon, le cuire et l’étaler sur une plaque pour le refroidir 30 min.","Battre les œufs, les cuire en omelette fine dans 1 cs d’huile, la rouler et la couper en lanières.","Faire revenir l’oignon haché 3 min à feu vif dans le reste d’huile, dans un wok ou une grande poêle.","Ajouter les petits pois et le jambon en dés, sauter 3 min.","Ajouter le riz et le faire sauter 5 min à feu vif en le détachant bien.","Ajouter la sauce soja, l’omelette et le poivre, mélanger 1 min."]'::jsonb, 'Recette parfaite pour finir un reste de riz. Ajouter des crevettes ou des carottes en dés pour varier.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('emince-de-dinde-aux-champignons-et-tagliatelles', 'recette', 'Émincé de dinde aux champignons et tagliatelles', 'viande', 'poelee', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Mettre une grande casserole d’eau salée à bouillir pour les tagliatelles.","Couper la dinde en fines lanières, saler et poivrer. La saisir 4 min à feu vif dans 1 cs d’huile, réserver.","Faire revenir les échalotes émincées 2 min, puis les champignons en lamelles 6 min avec le reste d’huile jusqu’à ce qu’ils soient dorés.","Ajouter la crème de riz et la moutarde, laisser épaissir 3 min.","Remettre la dinde 2 min pour la réchauffer sans la durcir. Cuire les tagliatelles pendant ce temps.","Mélanger les pâtes avec la sauce et servir avec le persil."]'::jsonb, 'Les champignons dorent mieux en une seule couche, sans couvercle. Conservation : 2 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('navarin-d-agneau-printanier', 'recette', 'Navarin d’agneau printanier', 'viande', 'mijote', 'pommes de terre', array['printemps']::text[], 4, 25, 90, null, true, true, null, array[]::text[], '["Saler l’agneau et le faire dorer 8 min dans l’huile dans une cocotte, en deux fois. Retirer l’excès de gras.","Ajouter l’oignon émincé et l’ail, cuire 3 min. Saupoudrer de farine, ajouter le concentré de tomate et remuer 1 min.","Couvrir d’eau à hauteur (environ 60 cl), ajouter le thym et le laurier. Couvrir et laisser mijoter 50 min à feu doux.","Ajouter les carottes, les navets et les pommes de terre coupés en morceaux. Cuire encore 30 min.","Ajouter les petits pois pour les 10 dernières minutes.","Goûter, poivrer et servir bien chaud."]'::jsonb, 'Plat de printemps : avec des légumes nouveaux, pas besoin de les éplucher. Se congèle. Meilleur le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-aux-champignons-et-creme-de-riz', 'recette', 'Poulet aux champignons et crème de riz', 'viande', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Mettre le riz à cuire.","Couper le poulet en morceaux, saler et poivrer. Le faire dorer 6 min dans 1 cs d’huile, réserver.","Faire revenir l’oignon émincé 3 min, puis les champignons en lamelles et l’ail 6 min avec le reste d’huile.","Déglacer au vin blanc en grattant les sucs et laisser réduire 2 min.","Ajouter la crème de riz et le poulet, cuire 8 min à feu doux.","Servir sur le riz, parsemé de persil."]'::jsonb, 'Un mélange de champignons (de Paris, pleurotes, shiitakés) rend le plat plus parfumé. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('colombo-de-porc', 'recette', 'Colombo de porc', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 60, 30, true, true, null, array[]::text[], '["Couper le porc en cubes et le mélanger avec la moitié du colombo, l’ail râpé et le jus du citron vert. Laisser 30 min si possible.","Faire dorer la viande 8 min dans l’huile dans une cocotte. Ajouter les oignons émincés et le reste de colombo, cuire 3 min.","Couvrir d’eau à hauteur, ajouter le thym et le sel. Laisser mijoter 35 min à couvert.","Ajouter les pommes de terre en cubes et cuire 15 min, puis la courgette en dés 10 min.","Cuire le riz.","Laisser réduire la sauce quelques minutes si besoin et servir avec le riz."]'::jsonb, 'Plat antillais. Les pommes de terre épaississent la sauce en cuisant. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('potee-au-chou-et-saucisse-de-morteau', 'recette', 'Potée au chou et saucisse de Morteau', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 20, 75, null, true, true, null, array[]::text[], '["Couper le chou en quartiers en retirant la partie dure du centre, le blanchir 5 min dans l’eau bouillante pour l’adoucir, puis l’égoutter.","Faire revenir les lardons et l’oignon émincé 5 min dans un grand faitout.","Ajouter le chou, les carottes en tronçons, le laurier, le thym, le bouillon et 1,5 L d’eau. Cuire 30 min à couvert.","Piquer la saucisse et l’ajouter avec les pommes de terre épluchées entières. Cuire encore 40 min à petit frémissement.","Couper la saucisse en rondelles épaisses, poivrer.","Servir les légumes et la saucisse avec un peu de bouillon."]'::jsonb, 'Servir avec de la moutarde. Le bouillon restant fait une très bonne soupe le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pot-au-feu', 'recette', 'Pot-au-feu', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 25, 180, null, true, true, null, array[]::text[], '["Mettre la viande dans un grand faitout, couvrir de 3 L d’eau froide et porter à ébullition. Écumer soigneusement la mousse qui remonte pendant 10 min.","Ajouter l’oignon coupé en deux, le bouillon, le thym, le laurier et le poivre. Laisser frémir 2 h à couvert, à tout petit feu.","Ajouter les carottes, les navets, le céleri et les poireaux ficelés, cuire 40 min.","Ajouter les pommes de terre et cuire encore 25 min. Saler en fin de cuisson.","Servir la viande tranchée et les légumes avec un peu de bouillon, la moutarde et du gros sel."]'::jsonb, 'Le bouillon dégraissé se boit en entrée ou se congèle. Les restes de viande font un excellent hachis parmentier.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('mafe-de-poulet', 'recette', 'Mafé de poulet', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 50, null, true, true, null, array[]::text[], '["Faire dorer le poulet 8 min dans l’huile dans une cocotte. Réserver.","Faire revenir les oignons émincés 5 min, ajouter l’ail, le paprika et le piment 1 min.","Ajouter le concentré et les tomates, puis délayer le beurre de cacahuète avec 50 cl d’eau chaude et le bouillon, et verser dans la cocotte.","Remettre le poulet, ajouter les carottes en rondelles et la patate douce en cubes. Couvrir et laisser mijoter 35 min en remuant de temps en temps (la sauce accroche).","Cuire le riz.","Goûter et saler si besoin. Servir avec le riz."]'::jsonb, 'La sauce épaissit beaucoup en refroidissant : ajouter de l’eau en réchauffant. Plat très rassasiant ; se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-a-la-provencale', 'recette', 'Poulet à la provençale', 'viande', 'mijote', 'riz', array['ete']::text[], 4, 20, 40, null, true, true, null, array[]::text[], '["Saler et poivrer le poulet. Le faire dorer côté peau 6 min puis 3 min de l’autre côté dans 2 cs d’huile, dans une cocotte. Réserver.","Faire revenir l’oignon émincé et l’ail 3 min. Déglacer au vin blanc.","Ajouter les tomates en morceaux, les courgettes en rondelles et les herbes de Provence. Remettre le poulet.","Couvrir et laisser mijoter 25 min, puis ajouter les olives et cuire 10 min à découvert.","Cuire le riz.","Servir avec un filet d’huile d’olive."]'::jsonb, 'En été, avec des tomates bien mûres, c’est un plat de saison très parfumé. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('carbonade-flamande', 'recette', 'Carbonade flamande', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 20, 150, null, true, true, null, array['four']::text[], '["Couper le bœuf en gros cubes, l’éponger, saler et poivrer. Le saisir en plusieurs fois dans l’huile très chaude, dans une cocotte. Réserver.","Faire fondre les oignons émincés 10 min à feu moyen dans la même cocotte, jusqu’à ce qu’ils soient dorés.","Remettre la viande, saupoudrer de farine et remuer 2 min.","Verser la bière, ajouter la cassonade, le vinaigre, le thym et le laurier. Étaler la moutarde sur le dessus (elle remplace le pain d’épices traditionnel).","Couvrir et laisser mijoter 2 h 30 à feu très doux, en remuant de temps en temps.","Cuire les pommes de terre à l’eau ou en frites au four, et servir avec la carbonade."]'::jsonb, 'Utiliser une bière brune pas trop amère. Encore meilleure le lendemain ; se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-poulet-pesto-et-tomates-cerises', 'recette', 'Pâtes au poulet, pesto et tomates cerises', 'viande', 'pates', 'pâtes', array['ete']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire les pâtes dans une grande casserole d’eau salée. Garder un verre d’eau de cuisson.","Couper le poulet en lanières, saler et poivrer. Le faire dorer 6 min dans l’huile.","Ajouter la courgette en demi-rondelles et cuire 4 min.","Ajouter les tomates cerises coupées en deux, cuire 2 min : elles doivent juste éclater.","Hors du feu, ajouter les pâtes, le pesto et 3 à 4 cs d’eau de cuisson pour rendre la sauce onctueuse.","Servir avec le parmesan."]'::jsonb, 'Ne jamais faire cuire le pesto : il perd sa couleur et son goût. Se mange aussi froid en salade.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-courgettes-au-boeuf-hache', 'recette', 'Gratin de courgettes au bœuf haché', 'viande', 'gratin', 'riz', array['ete']::text[], 4, 20, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Cuire le riz.","Couper les courgettes en rondelles, les faire revenir 8 min dans 1 cs d’huile pour qu’elles rendent leur eau. Saler.","Faire revenir l’oignon et l’ail hachés dans le reste d’huile, ajouter le bœuf et cuire 6 min en émiettant.","Ajouter les tomates et les herbes, cuire 10 min. Saler et poivrer.","Alterner courgettes et viande dans le plat, parsemer d’emmental.","Gratiner 25 min. Servir avec le riz."]'::jsonb, 'Bien précuire les courgettes, sinon le gratin rend de l’eau. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('moussaka-sans-lactose', 'recette', 'Moussaka sans lactose', 'viande', 'gratin', 'pommes de terre', array['ete']::text[], 4, 30, 50, 15, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Couper les aubergines en tranches de 1 cm, les badigeonner de 4 cs d’huile, saler et les rôtir 20 min sur des plaques.","Cuire les pommes de terre en rondelles 10 min à l’eau salée.","Faire revenir l’oignon et l’ail dans 1 cs d’huile, ajouter le bœuf 6 min, puis les tomates, le paprika et la cannelle. Laisser mijoter 15 min.","Béchamel : 1 cs d’huile, la farine, puis le lait en fouettant. Cuire 5 min, laisser tiédir et ajouter l’œuf battu, le sel et le poivre.","Baisser le four à 180 °C. Monter : pommes de terre, la moitié des aubergines, la viande, le reste des aubergines, puis la béchamel et le parmesan.","Cuire 40 min. Laisser reposer 15 min avant de couper."]'::jsonb, 'Rôtir les aubergines au four plutôt que les frire : moins grasses et tout aussi fondantes. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-citron-et-au-thym-boulgour', 'recette', 'Poulet au citron et au thym, boulgour', 'viande', 'roti-four', 'boulgour', array['printemps', 'ete']::text[], 4, 15, 40, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Mélanger le poulet avec le zeste et le jus d’un citron, l’ail écrasé, le thym, 2 cs d’huile, le sel et le poivre.","Couper les courgettes en tronçons et les oignons rouges en quartiers, les disposer dans un plat avec le reste d’huile.","Poser le poulet dessus, peau vers le haut, avec le second citron en rondelles. Enfourner 40 min.","Pendant ce temps, cuire le boulgour 12 min dans 1,5 fois son volume d’eau avec le bouillon, puis le laisser gonfler 5 min.","Mélanger le boulgour avec un peu de jus de cuisson du plat.","Servir le poulet et les légumes sur le boulgour."]'::jsonb, 'Le jus citronné du plat est la meilleure sauce : ne pas le jeter. Se mange aussi froid.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saucisses-a-la-tomate-et-polenta', 'recette', 'Saucisses à la tomate et polenta', 'viande', 'mijote', 'polenta', array['automne', 'hiver']::text[], 4, 10, 30, null, true, true, null, array[]::text[], '["Piquer les saucisses et les faire dorer 8 min dans 1 cs d’huile. Les couper en tronçons.","Faire revenir l’oignon et l’ail dans la même poêle 3 min, ajouter les tomates et les herbes. Remettre les saucisses et laisser mijoter 15 min.","Cuire les haricots verts 8 min à l’eau salée.","Polenta : porter 1 L d’eau salée à ébullition, verser la polenta en pluie en fouettant et cuire 5 min en remuant. Ajouter le parmesan et le reste d’huile.","Servir la polenta crémeuse avec les saucisses à la tomate et les haricots."]'::jsonb, 'La polenta durcit en refroidissant : le lendemain, la couper en tranches et la faire griller à la poêle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dinde-au-curry-et-patate-douce', 'recette', 'Dinde au curry et patate douce', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Couper la dinde en cubes et la patate douce en dés de 2 cm.","Faire dorer la dinde 5 min dans 1 cs d’huile, réserver.","Faire revenir l’oignon et l’ail 4 min dans le reste d’huile, ajouter le curry et le garam masala 1 min.","Ajouter la patate douce, le lait de coco et 10 cl d’eau, saler. Cuire 15 min à couvert.","Remettre la dinde et cuire 5 min, puis ajouter les épinards jusqu’à ce qu’ils tombent.","Cuire le riz et servir."]'::jsonb, 'La patate douce épaissit la sauce et la rend légèrement sucrée. Se congèle sans le riz.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('wok-de-boeuf-aux-legumes-et-nouilles', 'recette', 'Wok de bœuf aux légumes et nouilles', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire les nouilles selon le paquet, les rincer à l’eau froide et les égoutter.","Mélanger la sauce soja, le miel et 2 cs d’eau.","Faire chauffer le wok à feu très vif avec 1 cs d’huile. Saisir le bœuf 2 min en une seule couche, réserver.","Faire sauter l’oignon, l’ail et le gingembre 1 min, puis les légumes surgelés 5 min avec le reste d’huile.","Ajouter les nouilles, la sauce et le bœuf, mélanger 2 min.","Finir avec l’huile de sésame."]'::jsonb, 'Le secret du wok : un feu très vif et pas trop d’ingrédients à la fois, sinon tout bout au lieu de sauter.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cassoulet-express', 'recette', 'Cassoulet express', 'viande', 'mijote', 'haricots', array['automne', 'hiver']::text[], 4, 15, 45, null, true, true, 'cocotte allant au four', array['four']::text[], '["Préchauffer le four à 180 °C. Réchauffer les cuisses de canard 10 min à la poêle pour faire fondre leur graisse.","Faire dorer les saucisses coupées en tronçons 6 min dans 1 cs de graisse de canard.","Faire revenir l’oignon, la carotte en dés et l’ail 5 min. Ajouter les tomates, le paprika, le thym, le laurier et 20 cl d’eau.","Ajouter les haricots égouttés, les saucisses et le canard désossé en morceaux. Mélanger et verser dans un plat.","Parsemer de chapelure et cuire 30 min au four, en enfonçant la croûte une fois à mi-cuisson.","Poivrer et servir bien chaud."]'::jsonb, 'Plat très riche : une salade verte à côté. Se réchauffe et se congèle très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('parmentier-de-patate-douce-au-poulet', 'recette', 'Parmentier de patate douce au poulet', 'viande', 'gratin', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les patates douces et les pommes de terre en morceaux 20 min à l’eau salée. Les écraser avec le lait chaud, la muscade, sel et poivre.","Préchauffer le four à 200 °C.","Faire revenir l’oignon et l’ail dans l’huile, ajouter le poulet coupé en petits dés et cuire 6 min.","Ajouter les épinards décongelés et bien pressés, saler et poivrer.","Étaler le poulet aux épinards dans le plat, couvrir de purée et d’emmental.","Gratiner 25 min."]'::jsonb, 'Les pommes de terre donnent de la tenue à la purée de patate douce. Se congèle en portions.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gnocchis-poeles-saucisse-et-epinards', 'recette', 'Gnocchis poêlés, saucisse et épinards', 'viande', 'poelee', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Retirer la peau des saucisses et émietter la chair.","La faire dorer 6 min dans 1 cs d’huile à feu moyen-vif, réserver.","Dans la même poêle, faire dorer les gnocchis 6 à 8 min avec le reste d’huile, sans les cuire à l’eau avant : ils deviennent croustillants dehors et fondants dedans.","Ajouter l’ail et les tomates cerises coupées en deux, cuire 2 min.","Ajouter les épinards et la saucisse, mélanger jusqu’à ce que les épinards tombent.","Poivrer et servir avec le parmesan."]'::jsonb, 'Prêt en 25 min avec une seule poêle. Remplacer la saucisse par des pois chiches pour une version végétarienne.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-chorizo-et-a-la-tomate', 'recette', 'Pâtes au chorizo et à la tomate', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire les pâtes dans l’eau bouillante salée. Garder un verre d’eau de cuisson.","Couper le chorizo en petits dés et le faire revenir à sec 3 min : il rend une huile parfumée.","Ajouter l’oignon émincé et l’ail, cuire 3 min dans cette huile.","Ajouter les tomates, saler légèrement et laisser mijoter 10 min.","Ajouter les épinards, puis les pâtes et un peu d’eau de cuisson. Mélanger 1 min.","Servir avec le parmesan."]'::jsonb, 'Le chorizo est déjà très assaisonné : peu de sel. Un trait d’huile d’olive à la fin arrondit la sauce.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('riz-au-poulet-et-chorizo', 'recette', 'Riz au poulet et chorizo', 'viande', 'riz-plat', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Couper le poulet en morceaux et le chorizo en rondelles. Les faire dorer 8 min dans l’huile dans une grande sauteuse, réserver.","Faire revenir l’oignon et l’ail 4 min dans la graisse rendue, ajouter le paprika et le riz, remuer 2 min pour l’enrober.","Ajouter les tomates, 50 cl d’eau chaude avec le bouillon, puis remettre le poulet et le chorizo.","Couvrir et cuire 18 min à feu doux sans remuer.","Ajouter les petits pois, couvrir et cuire encore 5 min.","Servir avec des quartiers de citron."]'::jsonb, 'Plat unique façon paella, sans surveiller. Le riz au fond qui accroche un peu est un régal.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('goulash-de-boeuf', 'recette', 'Goulash de bœuf', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 120, null, true, true, null, array[]::text[], '["Couper le bœuf en cubes de 3 cm. Le saisir en plusieurs fois dans l’huile très chaude, réserver.","Faire fondre les oignons émincés 10 min à feu moyen. Ajouter l’ail, le cumin et le concentré de tomate.","Hors du feu (le paprika brûle facilement), ajouter le paprika et mélanger, puis remettre aussitôt la viande.","Ajouter les tomates, le bouillon, le laurier et 50 cl d’eau. Couvrir et laisser mijoter 1 h 15 à feu doux.","Ajouter les carottes en rondelles et les pommes de terre en cubes, cuire encore 40 min.","Rectifier l’assaisonnement et servir."]'::jsonb, 'Plat hongrois. Une cuillère de yaourt au soja nature sur le dessus remplace la crème aigre. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-paprika-et-creme-de-riz', 'recette', 'Poulet au paprika et crème de riz', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Saler le poulet et le faire dorer 8 min dans l’huile dans une cocotte. Réserver.","Faire fondre les oignons émincés 8 min, ajouter l’ail.","Hors du feu, ajouter le paprika et remuer 30 s, puis ajouter les tomates et 20 cl d’eau avec le bouillon.","Remettre le poulet, couvrir et laisser mijoter 25 min.","Ajouter la crème de riz et cuire 5 min à découvert. Cuire le riz pendant ce temps.","Servir parsemé de persil."]'::jsonb, 'Inspiré du paprikash hongrois. Mélanger paprika doux et un peu de paprika fumé pour plus de caractère.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-yassa-au-citron-et-aux-oignons', 'recette', 'Poulet yassa au citron et aux oignons', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 45, 60, true, true, null, array[]::text[], '["Marinade : presser les citrons, mélanger le jus avec la moutarde, l’ail écrasé, le piment, le sel et le poivre. Émincer finement les oignons et les ajouter à la marinade avec le poulet. Laisser au moins 1 h au frais (idéalement toute une nuit).","Égoutter le poulet en gardant la marinade et les oignons. Le faire dorer 8 min dans 2 cs d’huile bien chaude dans une cocotte, sur toutes les faces, puis le réserver.","Dans la même cocotte, mettre le reste d’huile et les oignons égouttés. Les faire fondre 15 min à feu moyen en remuant souvent : ils doivent devenir dorés et confits, sans brûler.","Remettre le poulet, verser la marinade, le laurier, le bouillon émietté et 20 cl d’eau. Couvrir et laisser mijoter 30 min à feu doux.","Ajouter les olives et cuire encore 10 min à découvert pour faire réduire la sauce.","Pendant ce temps, rincer le riz et le cuire dans 1,5 fois son volume d’eau salée, à couvert, 12 min, puis le laisser gonfler 5 min hors du feu.","Goûter la sauce : elle doit être acidulée et légèrement piquante. Servir le poulet et les oignons sur le riz."]'::jsonb, 'Astuce : la marinade d’une nuit rend le poulet très tendre. Conservation : 3 jours au frigo, se congèle très bien (sans le riz).', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-tikka-masala', 'recette', 'Poulet tikka masala', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, 30, true, true, null, array[]::text[], '["Couper le poulet en gros cubes. Le mélanger avec le yaourt au soja, la moitié du garam masala, le curcuma, le paprika, 1 gousse d’ail râpée et ½ cc de sel. Laisser mariner 30 min (ou la veille au frigo).","Faire chauffer 2 cs d’huile dans une grande poêle à feu vif. Saisir le poulet en deux fois, 4 min par fournée, pour qu’il soit bien coloré. Réserver.","Baisser le feu, ajouter le reste d’huile, les oignons hachés finement et cuire 8 min. Ajouter le gingembre râpé, le reste d’ail, le cumin et le reste de garam masala ; remuer 1 min jusqu’à ce que ça sente bon.","Ajouter le concentre de tomate, cuire 1 min, puis les tomates concassées. Laisser compoter 10 min.","Remettre le poulet avec son jus, verser la crème de riz et mijoter 10 min à feu doux. Rectifier le sel.","Cuire le riz basmati rincé dans 1,5 fois son volume d’eau, 12 min à couvert, puis 5 min de repos.","Servir parsemé de coriandre ciselée."]'::jsonb, 'Astuce : pour une sauce plus lisse, mixer la base tomate-oignons avant de remettre le poulet. Conservation : 3 jours au frigo, se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-korma-aux-noix-de-cajou-et-riz-complet', 'recette', 'Poulet korma aux noix de cajou et riz complet', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array['mixeur']::text[], '["Mettre le riz complet à cuire : rincer, couvrir de 2,5 fois son volume d’eau salée et cuire 30 à 35 min à couvert.","Faire tremper 40 g de noix de cajou 10 min dans de l’eau chaude, puis les mixer avec le lait de coco jusqu’à obtenir une crème lisse. Concasser le reste des noix.","Faire fondre les oignons émincés 8 min dans l’huile à feu moyen, sans trop colorer. Ajouter l’ail, le gingembre râpé et toutes les épices, remuer 1 min.","Ajouter le poulet en morceaux et le cuire 5 min en remuant pour qu’il soit enrobé d’épices.","Verser la crème de cajou, saler et laisser mijoter 15 min à feu doux, à couvert.","Hors du feu, incorporer le yaourt au soja et les pousses d’épinards : elles tombent en 1 min.","Servir avec le riz complet et les noix de cajou concassées grillées 2 min à sec dans une poêle."]'::jsonb, 'Plat doux, sans piment : idéal si on n’aime pas les plats relevés. Sans mixeur, utiliser 2 cs de beurre de cacahuète à la place des cajous mixées.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pilons-de-poulet-laques-miel-et-sesame-riz-et-brocoli', 'recette', 'Pilons de poulet laqués miel et sésame, riz et brocoli', 'viande', 'roti-four', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Mélanger la sauce soja, le miel, l’ail et le gingembre râpés, le vinaigre de riz et l’huile de sésame.","Entailler les pilons en 2 ou 3 endroits, les mettre dans un plat et les enrober de la moitié de la sauce. Laisser mariner 15 min si possible.","Enfourner 20 min, retourner les pilons, badigeonner du reste de sauce et cuire encore 20 min : ils doivent être bien laqués et le jus doit couler clair quand on pique près de l’os.","Pendant ce temps, cuire le riz. Couper le brocoli en fleurettes, les faire sauter 5 min dans l’huile neutre avec 3 cs d’eau, à couvert, pour qu’ils restent croquants.","Parsemer les pilons de sésame et d’oignon nouveau émincé à la sortie du four.","Servir avec le riz, le brocoli et le jus de cuisson du plat."]'::jsonb, 'Astuce : si la sauce brûle sur les bords du plat, ajouter un fond d’eau à mi-cuisson. Les pilons se mangent aussi froids, dans la boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-cidre-et-aux-pommes-puree-de-celeri', 'recette', 'Poulet au cidre et aux pommes, purée de céleri', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 45, null, true, true, null, array[]::text[], '["Saler et poivrer le poulet. Le faire dorer côté peau 6 min dans 1 cs d’huile, dans une cocotte, puis 3 min de l’autre côté. Réserver et retirer l’excès de gras.","Faire revenir les échalotes émincées et les champignons en quartiers 5 min. Ajouter une pomme coupée en dés et le thym.","Déglacer au cidre en grattant le fond, remettre le poulet, couvrir et mijoter 30 min à feu doux.","Purée : éplucher le céleri-rave et les pommes de terre, les couper en cubes et les cuire 20 min dans l’eau salée. Égoutter, écraser avec le lait chaud, 2 cs d’huile, la muscade, du sel et du poivre.","Couper les 2 autres pommes en quartiers et les dorer 5 min à la poêle sans matière grasse.","Sortir le poulet, ajouter la crème de riz et la moutarde dans la cocotte et faire réduire 5 min jusqu’à ce que la sauce nappe la cuillère.","Servir le poulet nappé de sauce, avec les quartiers de pomme et la purée."]'::jsonb, 'Le céleri-rave donne une purée légère et parfumée ; on peut le remplacer par plus de pommes de terre. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-thai-au-curry-vert-et-legumes-croquants', 'recette', 'Poulet thaï au curry vert et légumes croquants', 'viande', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Cuire le riz. Couper le poulet en lamelles, la courgette en demi-rondelles et les haricots en tronçons. Écraser la citronnelle avec le plat d’un couteau.","Faire chauffer l’huile dans un wok, ajouter la pâte de curry et la faire revenir 1 min. Verser le tiers du lait de coco et cuire 2 min jusqu’à ce que l’huile perle en surface.","Ajouter le poulet et le cuire 4 min en remuant.","Verser le reste du lait de coco, 10 cl d’eau, la citronnelle, la sauce poisson et la cassonade. Ajouter les haricots verts et cuire 8 min.","Ajouter la courgette et cuire 4 min : les légumes doivent rester croquants.","Retirer la citronnelle, ajouter le jus du citron vert et goûter : la sauce doit être à la fois salée, sucrée et acidulée.","Servir sur le riz avec les feuilles de basilic."]'::jsonb, 'Piquant : 2 cs de pâte = moyen. Commencer par 1 cs si on craint le piment. Conservation : 2 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('fajitas-de-poulet-guacamole-et-mais', 'recette', 'Fajitas de poulet, guacamole et maïs', 'viande', 'wrap', 'tortillas', array['printemps', 'ete']::text[], 4, 25, 15, null, true, true, null, array['micro-ondes']::text[], '["Couper le poulet en lanières. Le mélanger avec le cumin, le paprika fumé, l’origan, l’ail râpé, le jus d’½ citron vert, 2 cs d’huile et ½ cc de sel. Laisser 15 min.","Guacamole : écraser les avocats à la fourchette avec le jus d’1 citron vert, un peu de coriandre ciselée et une pincée de sel. Couvrir au contact avec un film.","Couper les tomates en petits dés et la salade en lanières. Égoutter le maïs.","Faire chauffer une grande poêle à feu vif avec le reste d’huile. Saisir les oignons rouges en lamelles 3 min, puis ajouter le poulet et cuire 6 à 7 min en remuant : il doit être doré. Ajouter le maïs 1 min.","Réchauffer les tortillas 20 s chacune dans une poêle sèche (ou 30 s au micro-ondes sous un torchon humide).","Chacun garnit ses tortillas : guacamole, poulet, salade, tomates, coriandre et un filet de citron vert."]'::jsonb, 'Pour la boîte à lunch, garder la garniture et les tortillas séparées et monter au dernier moment. Le guacamole noircit vite : le faire juste avant de manger.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-shawarma-pitas-et-sauce-tahini', 'recette', 'Poulet shawarma, pitas et sauce tahini', 'viande', 'wrap', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, 30, true, true, null, array['four']::text[], '["Désosser le poulet si besoin et le couper en lanières. Le mélanger avec les épices, 2 gousses d’ail râpées, le jus d’1 citron, 2 cs d’huile et le sel. Laisser mariner au moins 30 min.","Sauce : mélanger le tahini avec le jus du 2e citron, la dernière gousse d’ail râpée, une pincée de sel, puis 6 à 8 cs d’eau froide, petit à petit, jusqu’à obtenir une sauce lisse et coulante.","Préchauffer le four à 220 °C. Étaler le poulet sur une plaque avec le reste d’huile et cuire 20 à 25 min, en remuant à mi-cuisson, jusqu’à ce que les bords soient grillés.","Couper le concombre et les tomates en dés, l’oignon rouge en fines lamelles, ciseler le persil. Mélanger avec une pincée de sel.","Réchauffer les pitas 2 min au four.","Garnir les pitas de poulet, de crudités et napper de sauce tahini."]'::jsonb, 'Astuce : on peut aussi servir en assiette avec du boulgour. La sauce tahini se garde 4 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-cesar-au-poulet-et-croutons-maison', 'recette', 'Salade César au poulet et croûtons maison', 'viande', 'salade', 'pain', array['printemps', 'ete']::text[], 4, 25, 15, null, true, false, null, array[]::text[], '["Croûtons : couper le pain en dés, les mélanger avec 2 cs d’huile et 1 gousse d’ail écrasée. Les dorer 8 min à la poêle en remuant.","Saler et poivrer les filets de poulet. Les cuire 6 min de chaque côté dans 1 cs d’huile à feu moyen. Les laisser reposer 5 min puis les trancher.","Sauce : cuire l’œuf 1 min dans l’eau bouillante (il reste très coulant), le casser dans un bol. Ajouter la moutarde, la 2e gousse d’ail râpée, le jus du citron, la sauce poisson (elle remplace l’anchois), 20 g de parmesan et le poivre. Fouetter en versant 4 cs d’huile en filet.","Laver et essorer la salade, la couper en gros morceaux. Couper les tomates cerises en deux.","Mélanger la salade avec la sauce, ajouter le poulet, les tomates, les croûtons et le reste de parmesan en copeaux."]'::jsonb, 'Pour la boîte à lunch : sauce et croûtons à part, à ajouter au moment de manger.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-chasseur-pommes-de-terre-persillees', 'recette', 'Poulet chasseur, pommes de terre persillées', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 45, null, true, true, null, array[]::text[], '["Saler, poivrer et fariner légèrement le poulet. Le faire dorer 8 min dans 2 cs d’huile dans une cocotte. Réserver.","Faire revenir les échalotes émincées et les champignons en lamelles 5 min. Ajouter l’ail et le concentré de tomate, remuer 1 min.","Déglacer au vin blanc et laisser réduire 2 min. Ajouter les tomates, le thym et le laurier, puis remettre le poulet.","Couvrir et laisser mijoter 35 min à feu doux.","Pendant ce temps, cuire les pommes de terre coupées en morceaux 15 min à l’eau salée. Les égoutter et les faire dorer 5 min dans 1 cs d’huile avec la moitié du persil haché.","Parsemer le poulet du reste de persil et servir avec les pommes de terre."]'::jsonb, 'Encore meilleur réchauffé. Conservation : 3 jours au frigo, se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('kasha-au-poulet-champignons-et-oignons', 'recette', 'Kasha au poulet, champignons et oignons', 'viande', 'poelee', 'sarrasin', array['automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Faire griller le sarrasin à sec 3 min dans une casserole en remuant : il doit sentir la noisette.","Verser 50 cl d’eau bouillante avec le bouillon émietté, couvrir et cuire 12 min à feu doux jusqu’à absorption. Laisser gonfler 5 min.","Pendant ce temps, faire revenir les oignons émincés et la carotte râpée 6 min dans 2 cs d’huile.","Ajouter les champignons en lamelles et l’ail, cuire 6 min à feu vif pour qu’ils dorent.","Ajouter le poulet en dés et le paprika, cuire 6 min. Saler et poivrer.","Mélanger avec le sarrasin. Servir avec une cuillerée de yaourt au soja mélangé à l’aneth haché et au reste d’huile."]'::jsonb, 'Le sarrasin est riche en fibres et sans gluten. Il se réchauffe très bien à la poêle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('brochettes-de-dinde-au-citron-et-orzo-a-la-tomate', 'recette', 'Brochettes de dinde au citron et orzo à la tomate', 'viande', 'brochettes', 'pâtes', array['printemps', 'ete']::text[], 4, 25, 20, null, true, true, null, array[]::text[], '["Couper la dinde en cubes de 3 cm. Les mélanger avec le zeste et le jus d’1 citron, l’origan, l’ail râpé, 3 cs d’huile, le sel et le poivre. Laisser 20 min.","Couper la courgette en rondelles épaisses et l’oignon rouge en quartiers. Monter les brochettes en alternant dinde et légumes.","Orzo : faire revenir l’orzo 1 min dans 1 cs d’huile, ajouter le coulis et 50 cl d’eau salée chaude. Cuire 10 min en remuant souvent, comme des pâtes qui absorbent leur sauce.","Cuire les brochettes 10 à 12 min dans une poêle-gril ou une poêle bien chaude avec le reste d’huile, en les tournant régulièrement.","Servir l’orzo parsemé de feta émiettée et de basilic, avec les brochettes et des quartiers du 2e citron."]'::jsonb, 'Se fait aussi au barbecue ou à la plancha. Sans piques, cuire les cubes de dinde et les légumes en poêlée.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('escalopes-de-dinde-panees-puree-de-patate-douce-et-haricots-verts', 'recette', 'Escalopes de dinde panées, purée de patate douce et haricots verts', 'viande', 'poelee', 'patate douce', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 25, null, true, true, null, array[]::text[], '["Purée : éplucher les patates douces, les couper en cubes et les cuire 15 min à l’eau salée. Égoutter, écraser avec le lait chaud, du sel et du poivre.","Cuire les haricots verts 8 min à l’eau bouillante salée, les égoutter.","Aplatir les escalopes au rouleau entre deux feuilles de papier cuisson pour qu’elles aient la même épaisseur. Saler et poivrer.","Préparer trois assiettes : farine ; œufs battus ; chapelure mélangée au parmesan et au paprika. Passer chaque escalope dans la farine, l’œuf puis la chapelure en appuyant bien.","Cuire les escalopes 3 à 4 min de chaque côté dans l’huile chaude à feu moyen, en deux fois. Les égoutter sur du papier absorbant.","Servir avec la purée, les haricots verts et des quartiers de citron."]'::jsonb, 'Pour la boîte à lunch, réchauffer les escalopes au four ou à la poêle plutôt qu’au micro-ondes pour garder le croustillant.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saute-de-dinde-aux-abricots-et-ras-el-hanout-semoule', 'recette', 'Sauté de dinde aux abricots et ras el hanout, semoule', 'viande', 'saute', 'semoule', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Couper la dinde en cubes, les abricots en deux et les carottes en rondelles.","Dorer la dinde 5 min dans 2 cs d’huile dans une sauteuse, la réserver.","Faire fondre les oignons émincés 5 min, ajouter les épices et remuer 1 min.","Ajouter les carottes, les abricots, le miel, le bouillon émietté et 40 cl d’eau. Couvrir et cuire 15 min.","Remettre la dinde avec les pois chiches égouttés et cuire 8 min à découvert pour réduire la sauce.","Semoule : verser le même volume d’eau bouillante salée sur la semoule avec 1 cs d’huile, couvrir 5 min puis égrainer à la fourchette.","Servir parsemé d’amandes grillées à sec et de coriandre."]'::jsonb, 'Mélange sucré-salé façon tajine, prêt en 45 min. Conservation : 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('magret-de-canard-sauce-a-l-orange-et-puree-de-patate-douce', 'recette', 'Magret de canard, sauce à l’orange et purée de patate douce', 'viande', 'grillade', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 30, 8, true, true, null, array[]::text[], '["Sortir les magrets 20 min avant. Quadriller la peau au couteau sans entailler la chair. Saler et poivrer.","Purée : cuire les patates douces en cubes 15 min à l’eau salée, écraser avec le lait chaud, la cannelle, du sel et du poivre.","Poser les magrets côté peau dans une poêle froide, puis allumer à feu moyen : cuire 10 à 12 min en retirant la graisse au fur et à mesure (la garder pour des pommes de terre sautées).","Retourner les magrets et cuire 4 min côté chair pour une cuisson rosée. Les envelopper dans du papier aluminium et laisser reposer 8 min.","Sauce : vider la poêle, verser le jus de 2 oranges, le miel et le vinaigre balsamique. Réduire 4 min jusqu’à ce que ce soit sirupeux. Ajouter le jus de repos des magrets.","Cuire les haricots verts 8 min à l’eau salée.","Trancher les magrets, napper de sauce, servir avec la purée, les haricots et des suprêmes de la 3e orange."]'::jsonb, 'Plat de fête accessible. Réchauffer les tranches de magret 1 min seulement pour ne pas les dessécher.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('parmentier-de-canard-confit', 'recette', 'Parmentier de canard confit', 'viande', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 30, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Réchauffer les cuisses 10 min au four pour faire fondre la graisse.","Éplucher les pommes de terre et les cuire 20 min à l’eau salée. Les écraser avec le lait chaud, 2 cs de graisse de canard, la muscade et du poivre.","Retirer la peau et les os du canard, effilocher la chair.","Faire revenir les échalotes et l’ail hachés 3 min dans 1 cs de graisse de canard, ajouter la chair effilochée et le persil haché. Mélanger.","Étaler le canard dans le plat, couvrir de purée, lisser et parsemer de chapelure. Enfourner 20 à 25 min jusqu’à ce que le dessus soit doré.","Servir avec la salade assaisonnée de vinaigre, moutarde et huile d’olive."]'::jsonb, 'Le confit est déjà salé : goûter avant d’ajouter du sel. Se congèle très bien en portions.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lapin-a-la-moutarde-et-tagliatelles', 'recette', 'Lapin à la moutarde et tagliatelles', 'viande', 'mijote', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 60, null, true, true, null, array[]::text[], '["Badigeonner les cuisses de lapin de moutarde de Dijon, saler et poivrer.","Les dorer 8 min dans l’huile dans une cocotte, sur toutes les faces. Réserver.","Faire revenir les échalotes émincées et les champignons 5 min. Déglacer au vin blanc en grattant les sucs.","Remettre le lapin, ajouter 15 cl d’eau, le thym et le laurier. Couvrir et mijoter 50 min à feu doux : la chair doit se détacher facilement.","Retirer le lapin, ajouter la crème de riz et la moutarde à l’ancienne, faire réduire 5 min.","Cuire les tagliatelles selon le paquet, les égoutter et les mélanger avec un peu de sauce.","Servir le lapin nappé de sauce sur les tagliatelles, avec le persil."]'::jsonb, 'Le lapin est une viande maigre et riche en protéines. On peut le remplacer par des hauts de cuisse de poulet (40 min de cuisson).', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-aux-carottes', 'recette', 'Bœuf aux carottes', 'viande', 'mijote', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 150, null, true, true, null, array[]::text[], '["Couper le bœuf en cubes de 4 cm, l’éponger et le saler. Le saisir en deux fois dans l’huile très chaude, dans une cocotte, jusqu’à ce qu’il soit bien bruni. Réserver.","Faire revenir les oignons en quartiers 5 min. Ajouter l’ail et le concentré de tomate, puis saupoudrer de farine et remuer 1 min.","Déglacer au vin blanc, ajouter 60 cl d’eau, le bouillon émietté, le thym et le laurier. Remettre la viande.","Couvrir et laisser mijoter 1 h 30 à feu très doux.","Ajouter les carottes en grosses rondelles et cuire encore 45 min.","Ajouter les pommes de terre en gros morceaux pour les 25 dernières minutes. Vérifier que la viande se coupe à la cuillère.","Parsemer de persil et servir."]'::jsonb, 'Se fait aussi en cocotte-minute : 45 min sous pression puis 10 min avec les pommes de terre. Encore meilleur le lendemain ; se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('joues-de-boeuf-confites-au-vin-rouge-polenta-cremeuse', 'recette', 'Joues de bœuf confites au vin rouge, polenta crémeuse', 'viande', 'mijote', 'polenta', array['hiver']::text[], 4, 25, 180, null, true, true, null, array['four']::text[], '["Parer les joues (retirer les grosses parties nerveuses) et les couper en 2 ou 3 morceaux. Saler et poivrer.","Les saisir dans l’huile très chaude dans une cocotte, en plusieurs fois, 3 min par face. Réserver.","Faire revenir les oignons, les carottes en rondelles et l’ail 5 min. Ajouter le concentré de tomate.","Verser le vin, 20 cl d’eau, le zeste de l’orange en larges bandes, le thym et le laurier. Remettre les joues, porter à frémissement.","Couvrir et cuire 3 h à feu très doux (ou 3 h au four à 150 °C) : les joues doivent être fondantes. Retirer le couvercle les 20 dernières minutes pour réduire la sauce.","Polenta : porter à ébullition le lait et 60 cl d’eau salée, verser la polenta en pluie en fouettant, cuire 5 min en remuant. Ajouter le parmesan.","Servir les joues et leur sauce sur la polenta."]'::jsonb, 'La joue de bœuf devient très fondante après une longue cuisson. Préparer la veille : la sauce est meilleure et on retire facilement le gras figé.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-bulgogi-riz-et-concombre-marine', 'recette', 'Bœuf bulgogi, riz et concombre mariné', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 15, 30, true, true, null, array[]::text[], '["Marinade : râper la poire, l’ail et le gingembre, mélanger avec la sauce soja, la cassonade et l’huile de sésame. Y mettre le bœuf au moins 30 min.","Concombre : le couper en fines rondelles, ajouter le vinaigre de riz, une pincée de sel et le piment. Réserver au frais.","Cuire le riz.","Faire chauffer une grande poêle à feu très vif. Saisir l’oignon émincé et la carotte en julienne 3 min.","Ajouter le bœuf égoutté et le cuire 3 à 4 min en remuant, puis verser la marinade et faire réduire 2 min pour laquer la viande.","Servir sur le riz, parsemer d’oignon nouveau et de sésame, avec le concombre mariné."]'::jsonb, 'La poire attendrit la viande : ne pas la supprimer (une pomme marche aussi).', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-loc-lac-et-riz-a-la-tomate', 'recette', 'Bœuf loc lac et riz à la tomate', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array[]::text[], '["Couper le bœuf en cubes de 2 cm. Le mélanger avec la sauce soja, la sauce poisson, la cassonade et 2 gousses d’ail hachées. Laisser 20 min.","Riz à la tomate : faire revenir la dernière gousse d’ail et le concentré de tomate dans 1 cs d’huile, ajouter le riz rincé, remuer, puis 45 cl d’eau salée. Couvrir et cuire 12 min.","Sauce : mélanger le jus des citrons verts avec le poivre et une pincée de sel.","Couper les tomates en rondelles, l’oignon rouge en fines lamelles et disposer sur la salade.","Saisir le bœuf à feu très vif dans le reste d’huile, en deux fois, 2 min par fournée : il doit rester rosé à l’intérieur.","Servir le bœuf sur les crudités avec le riz, chacun trempe les morceaux dans la sauce citron-poivre."]'::jsonb, 'Plat cambodgien. La sauce citron vert et poivre est indispensable.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pho-au-boeuf-soupe-vietnamienne', 'recette', 'Pho au bœuf (soupe vietnamienne)', 'viande', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 20, 45, null, true, true, null, array[]::text[], '["Couper les oignons en deux et le gingembre en tranches. Les faire noircir 5 min à sec dans une casserole, face coupée vers le bas : c’est ce qui donne le goût fumé du bouillon.","Ajouter 2 L d’eau, les cubes de bouillon, la badiane, la cannelle, la sauce poisson et la cassonade. Laisser frémir 40 min, puis filtrer.","Mettre le bœuf 20 min au congélateur pour le trancher très finement.","Faire tremper les nouilles 10 min dans l’eau chaude (ou selon le paquet), les égoutter et les répartir dans les bols.","Disposer les tranches de bœuf crues sur les nouilles et verser le bouillon bouillant : il cuit la viande.","Servir avec les pousses de soja, l’oignon nouveau, les herbes, des quartiers de citron vert et le piment à part."]'::jsonb, 'Pour le lendemain, garder bouillon, nouilles et viande séparés, et cuire le bœuf 1 min dans le bouillon bouillant au moment de manger.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boeuf-steak', 400::numeric, null, null),
  (1, 'nouilles-riz', 400::numeric, null, null),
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('keftas-d-agneau-a-la-menthe-boulgour-et-salade-de-concombre', 'recette', 'Keftas d’agneau à la menthe, boulgour et salade de concombre', 'viande', 'boulettes', 'boulgour', array['printemps', 'ete']::text[], 4, 25, 20, null, true, true, null, array[]::text[], '["Mélanger l’agneau avec l’oignon râpé et bien égoutté, la moitié de la menthe et le persil hachés, les épices et ¾ cc de sel. Former 16 boulettes allongées.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée, couvrir et laisser gonfler 5 min.","Salade : couper le concombre et les tomates en dés, assaisonner avec le jus d’½ citron, 1 cs d’huile et une pincée de sel.","Sauce : mélanger le yaourt au soja avec l’ail râpé, le reste de menthe ciselée, une pincée de sel et le jus d’½ citron.","Cuire les keftas 8 à 10 min dans une poêle avec 2 cs d’huile, en les tournant pour qu’elles dorent de tous les côtés.","Servir les keftas sur le boulgour avec la salade et la sauce."]'::jsonb, 'Avec du bœuf haché 15 %, la recette marche aussi. Les keftas se congèlent crues.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('burgers-maison-au-cheddar-et-potatoes-au-four', 'recette', 'Burgers maison au cheddar et potatoes au four', 'viande', 'burger', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 35, null, true, true, null, array['four']::text[], '["Préchauffer le four à 210 °C. Couper les pommes de terre en quartiers avec la peau, les mélanger avec l’huile, le paprika et ½ cc de sel. Cuire 35 min sur une plaque en les retournant à mi-cuisson.","Sauce : mélanger la moutarde, le concentré de tomate, le miel et 1 cs d’eau.","Former 4 steaks de 125 g un peu plus larges que les pains, en creusant légèrement le centre avec le pouce (ils ne gonflent pas à la cuisson). Saler et poivrer juste avant de cuire.","Cuire les steaks 3 min dans une poêle très chaude, les retourner, poser une tranche de cheddar et cuire encore 2 à 3 min avec un couvercle pour faire fondre.","Toaster les pains coupés en deux 1 min dans la poêle.","Monter les burgers : sauce, salade, steak, tomate, oignon rouge en rondelles, chapeau. Servir avec les potatoes."]'::jsonb, 'Choisir des pains à burger sans lait ni beurre (lire l’étiquette). Pour le lendemain, garder le steak à part et le réchauffer à la poêle avant de monter le burger.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cannellonis-boeuf-epinards-et-tomate', 'recette', 'Cannellonis bœuf, épinards et tomate', 'viande', 'lasagnes', 'pâtes', array['automne', 'hiver']::text[], 4, 35, 35, null, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Faire décongeler les épinards dans une casserole 5 min, puis les presser fortement pour retirer l’eau.","Faire revenir l’oignon et l’ail hachés dans l’huile 4 min. Ajouter le bœuf et cuire 6 min en l’émiettant. Ajouter les épinards, la muscade, le sel et le poivre.","Plonger les feuilles de lasagnes 2 min dans l’eau bouillante salée pour les assouplir, les poser sur un torchon.","Préchauffer le four à 190 °C. Mélanger le coulis avec l’origan et 10 cl d’eau, en verser le tiers au fond du plat.","Garnir chaque feuille d’une bande de farce et la rouler. Ranger les cannellonis serrés dans le plat, côté soudure en dessous.","Napper du reste de sauce, couvrir de mozzarella en morceaux et de parmesan. Cuire 30 min."]'::jsonb, 'Les feuilles de lasagnes remplacent les tubes de cannellonis, plus faciles à garnir. Se congèle cuit.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boeuf-stroganoff-a-la-creme-de-riz-et-tagliatelles', 'recette', 'Bœuf stroganoff à la crème de riz et tagliatelles', 'viande', 'poelee', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire les tagliatelles dans une grande casserole d’eau salée.","Saisir le bœuf à feu très vif dans 1 cs d’huile, en deux fois, 1 à 2 min : il doit rester rosé. Réserver.","Dans la même poêle, faire revenir les oignons émincés 5 min avec le reste d’huile, puis les champignons en lamelles et l’ail 6 min.","Ajouter le paprika, la moutarde et la crème de riz. Laisser épaissir 3 min.","Remettre le bœuf et son jus 1 min seulement pour le réchauffer. Ajouter le jus de citron, saler et poivrer.","Servir sur les tagliatelles, parsemé de persil."]'::jsonb, 'Ne pas laisser bouillir le bœuf dans la sauce : il durcirait.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('daube-provencale-a-l-orange-et-aux-olives', 'recette', 'Daube provençale à l’orange et aux olives', 'viande', 'mijote', 'pâtes', array['automne', 'hiver']::text[], 4, 25, 180, 720, true, true, null, array[]::text[], '["La veille (facultatif mais conseillé) : mettre le bœuf en gros cubes à mariner avec le vin, l’ail écrasé, les herbes, le laurier et le zeste de l’orange.","Égoutter la viande en gardant la marinade. Dorer les lardons dans une cocotte, ajouter l’huile et saisir la viande en plusieurs fois.","Ajouter les oignons et les carottes en rondelles, cuire 5 min.","Verser la marinade et les tomates, porter à ébullition et laisser bouillir 2 min.","Couvrir et mijoter 2 h 30 à feu très doux. Ajouter les olives et le jus de l’orange 20 min avant la fin.","Cuire les pâtes et les servir nappées de sauce, avec la viande."]'::jsonb, 'La daube se fait idéalement la veille. Conservation : 4 jours au frigo, se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tacos-de-boeuf-aux-haricots-noirs-et-salsa-de-mais', 'recette', 'Tacos de bœuf aux haricots noirs et salsa de maïs', 'viande', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 20, null, true, true, null, array[]::text[], '["Salsa : mélanger le maïs égoutté, les tomates en dés, l’oignon rouge haché finement, la moitié de la coriandre, le jus d’1 citron vert et une pincée de sel.","Faire revenir l’oignon et l’ail hachés dans l’huile 4 min. Ajouter les épices et le concentré de tomate, remuer 1 min.","Ajouter le bœuf et cuire 6 min en l’émiettant.","Ajouter les haricots noirs rincés et 10 cl d’eau. Laisser mijoter 8 min en écrasant un peu de haricots pour lier. Saler.","Chauffer les tortillas dans une poêle sèche.","Garnir de viande, de salsa, de cheddar râpé et de coriandre. Servir avec des quartiers de citron vert."]'::jsonb, 'La garniture se réchauffe très bien ; monter les tacos au dernier moment.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pad-thai-au-poulet', 'recette', 'Pad thaï au poulet', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 15, null, true, true, null, array[]::text[], '["Faire tremper les nouilles dans l’eau tiède 20 min : elles doivent être souples mais encore fermes. Égoutter.","Sauce : mélanger la sauce poisson, la sauce soja, la cassonade, le concentré de tomate, le jus d’1 citron vert et 3 cs d’eau.","Faire chauffer le wok à feu vif avec 2 cs d’huile. Saisir le poulet en lamelles 4 min, réserver.","Faire revenir l’ail et le blanc des oignons nouveaux 1 min. Pousser sur le côté, casser les œufs et les brouiller 1 min.","Ajouter les nouilles et la sauce, mélanger 2 à 3 min jusqu’à ce que la sauce soit absorbée.","Remettre le poulet, ajouter les pousses de soja et le vert des oignons, mélanger 1 min.","Servir avec les cacahuètes concassées, la coriandre, le piment et le second citron vert."]'::jsonb, 'Le concentré de tomate remplace le tamarin, difficile à trouver. Les nouilles collent si elles trempent trop longtemps.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('filet-mignon-en-croute-d-herbes-puree-de-celeri-et-carottes-roties', 'recette', 'Filet mignon en croûte d’herbes, purée de céleri et carottes rôties', 'viande', 'roti-four', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 35, 5, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Couper les carottes en bâtonnets, les mélanger avec 1 cs d’huile, le miel et une pincée de sel, les étaler sur une plaque.","Saler et poivrer le filet mignon, le saisir 5 min dans 1 cs d’huile sur toutes les faces.","Mélanger la chapelure, le persil haché, le thym, l’ail râpé et 1 cs d’huile. Badigeonner le filet de moutarde et presser la croûte dessus.","Enfourner le filet avec les carottes pendant 20 à 25 min : la viande doit atteindre 65 °C à l’intérieur, encore légèrement rosée.","Purée : cuire le céleri-rave et les pommes de terre en cubes 20 min à l’eau salée, écraser avec le lait chaud, 1 cs d’huile, sel et poivre.","Laisser reposer la viande 5 min sous une feuille d’aluminium avant de la trancher. Servir avec la purée et les carottes."]'::jsonb, 'Un thermomètre de cuisson évite de dessécher le filet mignon. Le lendemain, servir les tranches tièdes plutôt que très chaudes.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('porc-a-l-ananas-aigre-doux-riz', 'recette', 'Porc à l’ananas aigre-doux, riz', 'viande', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array[]::text[], '["Couper le porc en cubes et les rouler dans 1 cs de Maïzena. Couper l’ananas en morceaux, la carotte en fines rondelles, la courgette en dés et l’oignon en pétales.","Sauce : mélanger le vinaigre, le concentré, la cassonade, la sauce soja, 1 cs de Maïzena et 10 cl d’eau.","Cuire le riz.","Saisir le porc 5 min à feu vif dans 2 cs d’huile, dans un wok. Réserver.","Faire sauter l’oignon, la carotte, l’ail et le gingembre 3 min dans le reste d’huile, puis la courgette et l’ananas 3 min.","Verser la sauce, remettre le porc et cuire 2 min jusqu’à ce que la sauce épaississe et devienne brillante.","Servir avec le riz."]'::jsonb, 'Le reste d’ananas se garde 3 jours au frigo ou se mange en dessert.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('travers-de-porc-laques-et-potatoes', 'recette', 'Travers de porc laqués et potatoes', 'viande', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 90, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 160 °C. Mélanger la sauce soja, le miel, le concentré, l’ail râpé, le paprika fumé et le cinq-épices.","Badigeonner les travers de la moitié de la sauce, les mettre dans un plat, couvrir de papier aluminium et cuire 1 h.","Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile et le sel.","Monter le four à 210 °C. Retirer l’aluminium, badigeonner les travers du reste de sauce, enfourner avec les pommes de terre sur une autre plaque pour 30 min, en arrosant les travers 2 fois.","Salade : émincer finement le chou rouge, ajouter la pomme en bâtonnets, le vinaigre, 1 cs d’huile et une pincée de sel. Laisser mariner pendant la cuisson.","Servir les travers bien laqués avec les potatoes et la salade de chou."]'::jsonb, 'La cuisson douce sous aluminium rend la viande fondante ; ne pas la sauter.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cotes-de-porc-flageolets-a-la-tomate-et-au-thym', 'recette', 'Côtes de porc, flageolets à la tomate et au thym', 'viande', 'poelee', 'haricots', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Sortir les côtes 15 min avant. Entailler le gras tous les 2 cm pour qu’elles ne se recroquevillent pas.","Faire revenir l’oignon et l’ail hachés dans 1 cs d’huile 4 min. Ajouter les tomates, le thym et le romarin, cuire 10 min.","Ajouter les flageolets rincés et les haricots verts, cuire 10 min à couvert. Saler et poivrer.","Saler les côtes, les cuire 4 à 5 min de chaque côté dans le reste d’huile à feu moyen-vif. Les laisser reposer 3 min.","Servir les côtes sur les flageolets, parsemées de persil."]'::jsonb, 'Les flageolets apportent fibres et protéines végétales. Côtes épaisses : finir 5 min au four à 180 °C.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('rougail-saucisse', 'recette', 'Rougail saucisse', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Piquer les saucisses et les plonger 5 min dans l’eau bouillante pour retirer l’excès de gras. Les couper en rondelles épaisses.","Les faire dorer 8 min dans l’huile dans une cocotte.","Ajouter les oignons émincés, cuire 5 min. Ajouter l’ail, le gingembre râpé, le curcuma et le piment, remuer 1 min.","Ajouter les tomates en dés et le thym. Couvrir et laisser mijoter 25 min, en remuant de temps en temps : la sauce doit être épaisse.","Réchauffer les haricots rouges rincés 10 min avec un fond d’eau et une pincée de sel (le « grain » réunionnais).","Cuire le riz. Servir avec les haricots et le persil."]'::jsonb, 'Plat réunionnais. Avec des saucisses fumées, c’est plus traditionnel.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('porc-effiloche-wraps-et-salade-de-chou-rouge', 'recette', 'Porc effiloché, wraps et salade de chou rouge', 'viande', 'wrap', 'tortillas', array['automne', 'hiver']::text[], 4, 20, 180, null, true, true, null, array['four']::text[], '["Frotter l’échine avec le paprika, le cumin, 1 cs de cassonade et le sel.","La saisir 8 min dans une cocotte sur toutes les faces. Ajouter les oignons en quartiers, l’ail, le concentré, le vinaigre, le reste de cassonade, le bouillon et 30 cl d’eau.","Couvrir et cuire 3 h au four à 150 °C (ou à feu très doux), en retournant la viande à mi-cuisson.","Effilocher la viande avec deux fourchettes et la mélanger avec la sauce réduite (faire réduire 10 min à découvert si besoin).","Salade : émincer finement le chou rouge, râper les carottes, mélanger avec le yaourt au soja, le jus du citron vert et une pincée de sel.","Garnir les tortillas chaudes de porc et de salade."]'::jsonb, 'En cocotte-minute : 1 h sous pression. La viande se congèle en portions.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('ramen-au-porc-et-oeuf-mollet', 'recette', 'Ramen au porc et œuf mollet', 'viande', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 25, 30, null, true, true, null, array[]::text[], '["Œufs mollets : les plonger 6 min 30 dans l’eau bouillante, puis dans l’eau glacée. Les écaler et les faire mariner dans 2 cs de sauce soja et 4 cs d’eau.","Bouillon : faire revenir l’ail et le gingembre râpés 1 min dans l’huile de sésame. Ajouter 1,8 L d’eau, les cubes de bouillon et les champignons émincés, frémir 15 min.","Hors du feu, délayer le miso dans une louche de bouillon et le reverser. Ajouter le reste de sauce soja. Goûter.","Saisir le porc 4 min à feu vif dans une poêle, avec 1 cs de la marinade des œufs.","Cuire les nouilles selon le paquet. Couper les pak choïs en quatre et les cuire 3 min dans le bouillon.","Répartir les nouilles dans les bols, verser le bouillon, ajouter le porc, les pak choïs, le maïs, l’œuf coupé en deux, l’oignon nouveau et le sésame."]'::jsonb, 'Ne pas faire bouillir le miso : il perd son goût. Pour le lendemain, garder nouilles et bouillon séparés.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('nouilles-sautees-au-porc-et-pak-choi', 'recette', 'Nouilles sautées au porc et pak choï', 'viande', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire les nouilles 1 min de moins que sur le paquet, les rincer à l’eau froide et les mélanger avec l’huile de sésame.","Sauce : mélanger la sauce hoisin, la sauce soja, le vinaigre et 3 cs d’eau.","Couper le pak choï en séparant les tiges (en tronçons) et les feuilles. Tailler la carotte en julienne.","Saisir le porc 4 min dans le wok très chaud avec l’huile neutre. Réserver.","Faire sauter l’ail, le gingembre, la carotte et les tiges de pak choï 3 min. Ajouter les feuilles 1 min.","Ajouter les nouilles, le porc et la sauce, mélanger 2 min à feu vif. Servir avec l’oignon nouveau et le sésame."]'::jsonb, 'Le pak choï se remplace par du chou chinois ou du brocoli.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-porc-caramelise-facon-banh-mi', 'recette', 'Bol de porc caramélisé façon bánh mì', 'viande', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, null, true, false, null, array[]::text[], '["Pickles express : mélanger le vinaigre de riz, le sucre, le sel et 6 cs d’eau. Y plonger les carottes en julienne et les radis en rondelles. Laisser au moins 20 min.","Mariner le porc avec la sauce poisson, 1 cs de cassonade, l’ail haché et la citronnelle hachée très finement.","Cuire le riz.","Saisir le porc 4 min à feu vif dans l’huile. Ajouter le reste de cassonade et cuire 2 min pour caraméliser.","Couper le concombre en bâtonnets.","Composer les bols : riz, porc, pickles égouttés, concombre, coriandre et un peu de piment."]'::jsonb, 'Les pickles se gardent une semaine au frigo. Se mange tiède ou froid, parfait en boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('choucroute-garnie-legere', 'recette', 'Choucroute garnie légère', 'viande', 'mijote', 'pommes de terre', array['hiver']::text[], 4, 15, 50, null, true, true, null, array[]::text[], '["Rincer la choucroute à l’eau froide et bien l’égoutter (elle sera moins acide).","Faire revenir l’oignon émincé dans l’huile 4 min dans une grande cocotte.","Ajouter la moitié de la choucroute, l’échine coupée en 4 tranches, le reste de choucroute, le vin, 20 cl d’eau, le laurier et le poivre. Couvrir et cuire 30 min à feu doux.","Piquer la saucisse de Morteau et l’ajouter avec les pommes de terre épluchées entières. Cuire encore 25 min.","Couper la saucisse en rondelles et servir avec la moutarde."]'::jsonb, 'Version avec deux viandes seulement, moins grasse que la choucroute traditionnelle. Encore meilleure réchauffée.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('spaghetti-carbonara-sans-creme', 'recette', 'Spaghetti carbonara sans crème', 'viande', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les spaghetti dans une grande casserole d’eau salée. Garder un grand verre d’eau de cuisson.","Pendant ce temps, faire dorer les lardons à sec 6 min dans une grande poêle avec la gousse d’ail écrasée (la retirer ensuite).","Battre 2 œufs entiers et 2 jaunes avec le parmesan et beaucoup de poivre (garder les 2 blancs pour une omelette).","Égoutter les pâtes, les verser dans la poêle des lardons hors du feu et mélanger.","Ajouter le mélange œufs-parmesan et 4 cs d’eau de cuisson en remuant vivement : la sauce doit devenir crémeuse sans faire d’œufs brouillés. Ajouter de l’eau si elle épaissit trop.","Servir aussitôt avec la salade assaisonnée de vinaigre et d’huile."]'::jsonb, 'La vraie carbonara n’a pas de crème : c’est l’œuf et l’eau des pâtes qui font la sauce. Le lendemain, la réchauffer à la poêle avec 2 cs d’eau en remuant.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('galettes-completes-jambon-oeuf-et-fromage', 'recette', 'Galettes complètes jambon, œuf et fromage', 'viande', 'galettes', 'sarrasin', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array['four']::text[], '["Faire revenir les champignons émincés 6 min dans 1 cs d’huile, saler.","Faire chauffer une grande poêle à feu moyen avec un filet d’huile. Poser une galette, parsemer d’emmental au centre.","Casser un œuf au milieu, étaler le blanc avec le dos d’une cuillère sans crever le jaune. Ajouter une tranche de jambon et des champignons.","Cuire 3 à 4 min jusqu’à ce que le blanc soit pris, puis replier les bords en carré.","Recommencer pour les autres galettes en gardant les premières au four à 100 °C.","Servir avec la salade assaisonnée de moutarde, vinaigre et huile."]'::jsonb, '6 galettes pour 4 portions (1 ou 2 par personne). Le lendemain, les réchauffer 3 min à la poêle à couvert.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-poireaux-au-jambon-et-pommes-de-terre', 'recette', 'Gratin de poireaux au jambon et pommes de terre', 'viande', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre en rondelles 12 min à l’eau salée. Couper les poireaux en tronçons de 10 cm et les cuire 12 min à la vapeur ou à l’eau.","Préchauffer le four à 200 °C.","Béchamel : chauffer 3 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait petit à petit en fouettant. Cuire 5 min jusqu’à épaississement. Ajouter la moutarde, la muscade, le sel, le poivre et la moitié de l’emmental.","Rouler chaque tronçon de poireau bien égoutté dans une demi-tranche de jambon.","Huiler le plat, étaler les pommes de terre, poser les roulés et napper de béchamel. Parsemer du reste d’emmental.","Gratiner 20 min."]'::jsonb, 'Bien égoutter les poireaux, sinon le gratin rend de l’eau.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tarte-flambee-aux-oignons-et-lardons', 'recette', 'Tarte flambée aux oignons et lardons', 'viande', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C (ou au maximum) avec la plaque à l’intérieur.","Émincer les oignons très finement.","Mélanger la crème de riz et le yaourt au soja avec la muscade, le sel et le poivre.","Dérouler les pâtes sur du papier cuisson et les étaler plus finement au rouleau. Étaler la crème jusqu’au bord, répartir les oignons et les lardons.","Faire glisser sur la plaque chaude et cuire 12 à 15 min, jusqu’à ce que les bords soient bien dorés.","Servir avec la salade assaisonnée."]'::jsonb, 'La plaque préchauffée donne une pâte croustillante. Se mange aussi froide.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pizza-jambon-champignons-et-mozzarella', 'recette', 'Pizza jambon, champignons et mozzarella', 'viande', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque à l’intérieur.","Mélanger le coulis avec l’origan, 1 cs d’huile et le sel.","Émincer les champignons et les faire sauter 3 min à feu vif pour qu’ils ne rendent pas d’eau sur la pizza.","Étaler les pâtes, les napper de sauce en laissant 1 cm de bord. Répartir le jambon, les champignons, la mozzarella égouttée et déchirée, et les olives.","Cuire 12 à 15 min sur la plaque chaude.","À la sortie du four, ajouter la roquette et un filet d’huile."]'::jsonb, '2 pizzas pour 4 portions. Bien égoutter la mozzarella sur du papier absorbant.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('merguez-legumes-rotis-a-la-harissa-et-semoule', 'recette', 'Merguez, légumes rôtis à la harissa et semoule', 'viande', 'roti-four', 'semoule', array['ete']::text[], 4, 20, 35, null, true, true, null, array['four']::text[], '["Préchauffer le four à 210 °C.","Couper courgettes et aubergine en gros dés, les oignons en quartiers. Mélanger avec la harissa, le cumin, 3 cs d’huile et le sel.","Étaler sur une grande plaque avec les pois chiches égouttés, enfourner 20 min.","Ajouter les tomates cerises et les merguez, remettre 15 min en retournant les merguez à mi-cuisson.","Semoule : la couvrir du même volume d’eau bouillante salée avec 1 cs d’huile, attendre 5 min et égrainer. Ajouter le jus du citron et la menthe ciselée.","Servir la semoule avec les légumes rôtis et les merguez."]'::jsonb, 'Harissa : 1 cs = relevé. En mettre moins si on craint le piquant.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-de-pois-casses-au-lard-fume', 'recette', 'Soupe de pois cassés au lard fumé', 'viande', 'soupe', 'légumineuses', array['automne', 'hiver']::text[], 4, 15, 60, null, true, true, null, array['mixeur']::text[], '["Rincer les pois cassés.","Faire dorer les lardons à sec dans une grande casserole. En garder un tiers pour la fin.","Ajouter l’huile, l’oignon, le poireau et les carottes émincés, cuire 5 min.","Ajouter les pois cassés, l’ail, le laurier, le thym, le bouillon et 1,5 L d’eau. Cuire 50 min à feu doux, en remuant de temps en temps (ça accroche).","Retirer le laurier, mixer, poivrer et saler si besoin (les lardons salent déjà).","Servir avec les lardons réservés et des tranches de pain grillé."]'::jsonb, 'Soupe complète et riche en fibres. Elle épaissit en refroidissant : ajouter de l’eau en réchauffant. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tajine-d-agneau-aux-pruneaux-et-amandes', 'recette', 'Tajine d’agneau aux pruneaux et amandes', 'viande', 'tajine', 'semoule', array['automne', 'hiver']::text[], 4, 20, 105, null, true, true, null, array[]::text[], '["Faire dorer l’agneau en morceaux dans 2 cs d’huile dans une cocotte, en deux fois. Réserver.","Faire fondre les oignons émincés 8 min. Ajouter l’ail et les épices, remuer 1 min.","Remettre la viande, ajouter le bouillon et 50 cl d’eau. Couvrir et mijoter 1 h 15 à feu doux.","Ajouter les pruneaux et le miel, cuire encore 25 min à découvert : la sauce doit être sirupeuse et la viande fondante.","Faire griller les amandes et le sésame 3 min à sec.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile.","Servir parsemé d’amandes, de sésame et de coriandre."]'::jsonb, 'Plat sucré-salé de fête. Se prépare la veille ; se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-d-agneau-aux-epinards', 'recette', 'Curry d’agneau aux épinards', 'viande', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 75, null, true, true, null, array['mixeur']::text[], '["Faire dorer l’agneau en morceaux dans 2 cs d’huile, en deux fois. Réserver.","Faire revenir les oignons hachés 8 min, ajouter l’ail, le gingembre et les épices, remuer 1 min.","Ajouter les tomates, la viande et 30 cl d’eau. Couvrir et mijoter 1 h.","Faire décongeler les épinards à la poêle, les presser et les mixer grossièrement.","Ajouter les épinards au curry, cuire 10 min à découvert. Hors du feu, ajouter le yaourt au soja.","Servir avec le riz."]'::jsonb, 'Inspiré du saag gosht indien. Se congèle très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tomates-farcies-et-riz', 'recette', 'Tomates farcies et riz', 'viande', 'farci', 'riz', array['ete']::text[], 4, 30, 45, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Choisir 8 belles tomates, couper un chapeau, les évider avec une cuillère et réserver la pulpe. Saler l’intérieur et les retourner 10 min sur une grille.","Farce : mélanger la chair à saucisse, l’oignon et l’ail hachés, le persil, la chapelure, l’œuf, les herbes et le poivre.","Remplir les tomates, remettre les chapeaux et les ranger dans un plat huilé.","Mélanger le riz cru avec la pulpe hachée, 30 cl d’eau et une pincée de sel, le verser autour des tomates : il cuit dans le jus.","Arroser d’huile et enfourner 45 min. Vérifier à mi-cuisson que le riz a encore assez de liquide, sinon ajouter un peu d’eau."]'::jsonb, 'Le riz cuit dans le jus des tomates : il est très parfumé. Les tomates farcies se réchauffent bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('courgettes-farcies-au-boeuf-et-boulgour', 'recette', 'Courgettes farcies au bœuf et boulgour', 'viande', 'farci', 'boulgour', array['ete']::text[], 4, 25, 35, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Couper 4 courgettes en deux dans la longueur, les creuser en laissant 1 cm de chair. Hacher la chair retirée.","Cuire le boulgour 10 min dans 2 fois son volume d’eau salée, égoutter.","Faire revenir l’oignon et l’ail hachés dans 1 cs d’huile 3 min, ajouter le bœuf et la chair de courgette, cuire 8 min. Ajouter le cumin, le boulgour, la menthe ciselée, sel et poivre.","Verser le coulis au fond du plat. Remplir les courgettes de farce, les poser sur la sauce.","Parsemer de feta, arroser du reste d’huile et cuire 35 min."]'::jsonb, 'Choisir des courgettes droites et moyennes. Les rondes de Nice marchent aussi.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tom-kha-kai-soupe-de-poulet-coco-citronnelle', 'recette', 'Tom kha kai (soupe de poulet coco-citronnelle)', 'viande', 'soupe', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Couper la citronnelle en tronçons de 3 cm et l’écraser, trancher le gingembre.","Porter à frémissement 80 cl d’eau avec le bouillon, la citronnelle et le gingembre, cuire 10 min pour infuser.","Ajouter le lait de coco, le poulet en fines lamelles et les champignons émincés. Cuire 8 min sans faire bouillir fort.","Ajouter les tomates cerises coupées en deux, la sauce poisson, la cassonade et le jus des citrons verts. Goûter : salé, acide et doux à la fois.","Cuire le riz.","Servir la soupe avec un bol de riz et beaucoup de coriandre."]'::jsonb, 'On ne mange pas la citronnelle ni le gingembre en tranches : les laisser de côté.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-boeuf-thaie-et-nouilles-de-riz', 'recette', 'Salade de bœuf thaïe et nouilles de riz', 'viande', 'salade', 'nouilles', array['ete']::text[], 4, 25, 10, null, true, false, null, array[]::text[], '["Sauce : mélanger le jus des citrons verts, la sauce poisson, la cassonade, l’ail râpé et le piment.","Cuire les nouilles de riz selon le paquet, les rincer à l’eau froide et les égoutter.","Saisir le bœuf 2 à 3 min de chaque côté dans l’huile à feu très vif, le laisser reposer 5 min puis le trancher finement.","Couper le concombre en demi-rondelles, les tomates en deux, l’oignon en fines lamelles.","Mélanger les nouilles, les légumes, les herbes, le bœuf et la sauce.","Parsemer de cacahuètes concassées."]'::jsonb, 'Salade fraîche et complète. Dans la boîte à lunch, mettre la sauce à part.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('brochettes-de-porc-au-paprika-fume-et-pommes-de-terre-grillees', 'recette', 'Brochettes de porc au paprika fumé et pommes de terre grillées', 'viande', 'brochettes', 'pommes de terre', array['printemps', 'ete']::text[], 4, 25, 30, null, true, true, null, array[]::text[], '["Couper le porc en cubes, le mariner 20 min avec le paprika fumé, l’ail râpé, le jus du citron, l’origan, 2 cs d’huile et ½ cc de sel.","Cuire les pommes de terre entières 15 min à l’eau salée, les couper en deux et les faire griller 10 min face coupée dans 2 cs d’huile.","Monter les brochettes en alternant porc, oignon rouge et rondelles de courgette.","Les cuire 12 min à la poêle-gril (ou au barbecue) avec le reste d’huile, en les tournant.","Sauce : mélanger le yaourt au soja avec la ciboulette ciselée, une pincée de sel et de poivre.","Servir les brochettes avec les pommes de terre et la sauce."]'::jsonb, 'Parfait au barbecue. Faire tremper les piques en bois 30 min pour qu’elles ne brûlent pas.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saltimbocca-de-dinde-au-jambon-cru-gnocchis-poeles', 'recette', 'Saltimbocca de dinde au jambon cru, gnocchis poêlés', 'viande', 'poelee', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Aplatir les escalopes, les couper en deux. Poser sur chacune une tranche de jambon cru et un peu de romarin, fixer avec un cure-dent. Fariner légèrement côté viande.","Faire dorer les gnocchis 6 à 8 min dans 2 cs d’huile à feu moyen-vif, sans les cuire avant. Ajouter les épinards et l’ail haché pour la dernière minute.","Cuire les saltimbocca 2 min côté jambon, puis 2 min côté dinde dans le reste d’huile.","Les retirer, verser le vin blanc dans la poêle et faire réduire 2 min en grattant les sucs. Ajouter le jus de citron.","Servir la dinde nappée de jus avec les gnocchis aux épinards."]'::jsonb, 'Pas besoin de sel : le jambon cru suffit.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-au-vinaigre-et-a-la-tomate-riz', 'recette', 'Poulet au vinaigre et à la tomate, riz', 'viande', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Saler et poivrer le poulet. Le dorer 8 min côté peau puis 3 min de l’autre dans l’huile, dans une cocotte.","Retirer l’excès de gras. Ajouter les échalotes émincées et l’ail en chemise, cuire 3 min.","Verser le vinaigre et laisser réduire de moitié à feu vif (2 à 3 min) : l’acidité s’adoucit.","Ajouter le vin blanc, les tomates, le concentré et le thym. Couvrir et mijoter 30 min.","Cuire le riz.","Retirer le poulet, faire réduire la sauce 5 min si besoin. Servir avec le riz et le persil."]'::jsonb, 'Grand classique lyonnais. Presser les gousses d’ail confites sur le riz.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('orge-perle-facon-pilaf-poulet-et-poireaux', 'recette', 'Orge perlé façon pilaf, poulet et poireaux', 'viande', 'riz-plat', 'orge', array['automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Couper le poulet en dés, le dorer 5 min dans 1 cs d’huile dans une cocotte. Réserver.","Faire revenir les poireaux émincés, la carotte en dés et les champignons 6 min dans le reste d’huile.","Ajouter l’orge rincé, remuer 2 min pour l’enrober, puis verser le vin blanc.","Ajouter 1 L d’eau chaude avec les cubes de bouillon et le thym. Couvrir et cuire 30 min à feu doux, en remuant de temps en temps, jusqu’à ce que l’orge soit tendre.","Remettre le poulet 5 min. Ajouter le parmesan et le persil, poivrer."]'::jsonb, 'L’orge perlé est riche en fibres et reste ferme au réchauffage.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('petit-epeautre-mijote-aux-saucisses-et-legumes', 'recette', 'Petit épeautre mijoté aux saucisses et légumes', 'viande', 'mijote', 'épeautre', array['automne', 'hiver']::text[], 4, 15, 50, 60, true, true, null, array[]::text[], '["Faire tremper le petit épeautre 1 h si possible (sinon prévoir 10 min de cuisson en plus).","Dorer les saucisses coupées en tronçons dans l’huile, dans une cocotte, 6 min. Réserver.","Faire revenir l’oignon, les carottes en rondelles et le céleri émincé 5 min.","Ajouter l’épeautre égoutté, l’ail, le laurier, le thym, le bouillon et 90 cl d’eau. Couvrir et cuire 25 min.","Ajouter le chou émincé et les saucisses, cuire encore 20 min. Poivrer."]'::jsonb, 'Plat d’hiver complet. Le petit épeautre se remplace par de l’orge perlé.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poulet-satay-sauce-cacahuete-nouilles-et-concombre', 'recette', 'Poulet satay sauce cacahuète, nouilles et concombre', 'viande', 'brochettes', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, null, true, true, null, array[]::text[], '["Couper le poulet en lanières. Les mélanger avec 1 cs de sauce soja, le curry, le curcuma et 1 cs d’huile. Les enfiler sur des piques en accordéon.","Sauce : chauffer doucement le beurre de cacahuète, le lait de coco, le reste de sauce soja, la cassonade, l’ail râpé et le jus d’1 citron vert en remuant jusqu’à ce que ce soit lisse.","Cuire les nouilles selon le paquet, les rincer à l’eau froide.","Cuire les brochettes 8 à 10 min dans une poêle-gril avec le reste d’huile.","Couper le concombre et la carotte en bâtonnets.","Servir les brochettes sur les nouilles avec les crudités, la sauce, les cacahuètes et la coriandre."]'::jsonb, 'La sauce cacahuète se garde 4 jours au frigo ; la détendre avec un peu d’eau chaude.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-de-crevettes-au-lait-de-coco', 'recette', 'Curry de crevettes au lait de coco', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Faire décongeler les crevettes dans une passoire sous un filet d’eau froide, puis les éponger. Mettre le riz à cuire.","Faire fondre l’oignon émincé 5 min dans l’huile, ajouter l’ail, le gingembre râpé et le curry, remuer 1 min.","Ajouter les tomates et le lait de coco, saler et laisser mijoter 10 min à découvert : la sauce doit épaissir.","Ajouter les épinards, puis les crevettes : 2 min suffisent pour les réchauffer (déjà cuites, elles durcissent si elles cuisent plus).","Ajouter le jus du citron vert et goûter.","Servir sur le riz, parsemé de coriandre."]'::jsonb, 'Avec des crevettes crues, compter 3 à 4 min de cuisson. Au réchauffage, juste tiédir. Conservation : 2 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('parmentier-de-colin', 'recette', 'Parmentier de colin', 'poisson', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre épluchées en morceaux 20 min à l’eau salée.","Pendant ce temps, faire fondre les poireaux émincés 10 min à couvert dans 1 cs d’huile avec une pincée de sel.","Pocher le colin 5 min dans l’eau frémissante salée (il peut être encore surgelé), l’égoutter et l’effeuiller en retirant les arêtes éventuelles. Arroser du jus de citron.","Préchauffer le four à 200 °C. Écraser les pommes de terre avec le lait chaud, 2 cs d’huile, la muscade, sel et poivre.","Dans le plat, étaler les poireaux, puis le poisson, puis la purée. Parsemer d’emmental.","Gratiner 20 à 25 min."]'::jsonb, 'Bien égoutter le poisson pour éviter un parmentier qui rend de l’eau. Se congèle en portions.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-au-four-pommes-de-terre-et-haricots-verts', 'recette', 'Saumon au four, pommes de terre et haricots verts', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, 'grande plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C. Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile, l’ail écrasé, les herbes, le sel et le poivre.","Les rôtir 25 min sur une plaque.","Cuire les haricots verts 6 min à l’eau bouillante salée et les égoutter.","Ajouter les haricots sur la plaque, poser les pavés de saumon, les saupoudrer de paprika et les arroser du reste d’huile. Ajouter des rondelles de citron.","Cuire encore 12 à 15 min : le saumon doit rester nacré au centre.","Servir avec un filet de jus de citron."]'::jsonb, 'Un pavé surgelé se cuit sans décongeler : compter 20 min au lieu de 12. Au réchauffage, quelques secondes au micro-ondes suffisent.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-thon-et-a-la-tomate', 'recette', 'Pâtes au thon et à la tomate', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire les pâtes dans une grande casserole d’eau salée.","Faire revenir l’oignon émincé 4 min dans l’huile, ajouter l’ail 1 min.","Ajouter les tomates et l’origan, laisser mijoter 12 min.","Ajouter le thon égoutté émietté et les olives, réchauffer 2 min sans trop remuer pour garder des morceaux.","Mélanger avec les pâtes égouttées et un peu d’eau de cuisson.","Servir avec le parmesan et du poivre."]'::jsonb, 'Ajouter 1 cs de câpres ou le zeste d’un citron pour réveiller la sauce. Plat de placard, toujours faisable.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quiche-thon-tomate-et-moutarde', 'recette', 'Quiche thon, tomate et moutarde', 'poisson', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, 10, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte et la piquer.","Étaler la moutarde au fond de la pâte : elle l’imperméabilise et parfume la quiche.","Répartir le thon émietté, puis les tomates en rondelles épépinées.","Battre les œufs avec le lait, la crème de riz, le sel et le poivre, verser sur la garniture.","Parsemer d’emmental et cuire 35 à 40 min.","Laisser tiédir 10 min. Servir avec une salade verte."]'::jsonb, 'Épépiner les tomates évite une quiche détrempée. Bonne chaude ou froide.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('colin-a-la-provencale-et-riz', 'recette', 'Colin à la provençale et riz', 'poisson', 'mijote', 'riz', array['ete']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Mettre le riz à cuire.","Faire revenir l’oignon et l’ail 4 min dans 2 cs d’huile dans une sauteuse.","Ajouter les tomates en dés, la courgette en demi-rondelles et les herbes. Saler et cuire 15 min.","Ajouter les olives, poser le colin sur les légumes, saler et poivrer.","Couvrir et cuire 8 à 10 min à feu doux : le poisson doit s’effeuiller facilement.","Arroser du reste d’huile, parsemer de basilic et servir avec le riz."]'::jsonb, 'Cuire le poisson sur les légumes à couvert le garde moelleux. En hiver, prendre une boîte de tomates concassées.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cabillaud-au-lait-de-coco-et-gingembre', 'recette', 'Cabillaud au lait de coco et gingembre', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Mettre le riz à cuire. Couper les carottes en fines rondelles.","Faire revenir l’oignon, l’ail et le gingembre râpé 4 min dans l’huile, ajouter le curcuma.","Ajouter les carottes, le lait de coco et 10 cl d’eau, saler. Cuire 10 min.","Poser le cabillaud en gros morceaux dans la sauce, couvrir et cuire 7 min à feu doux sans remuer.","Ajouter le jus du citron vert.","Servir sur le riz avec la coriandre."]'::jsonb, 'Secouer la poêle au lieu de remuer pour garder de beaux morceaux de poisson.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('paella-express-aux-crevettes-et-colin', 'recette', 'Paella express aux crevettes et colin', 'poisson', 'riz-plat', 'riz', array['ete']::text[], 4, 20, 35, 5, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail hachés 4 min dans l’huile dans une grande poêle.","Ajouter les tomates en dés, le paprika et le curcuma, cuire 3 min.","Ajouter le riz et remuer 2 min pour bien l’enrober.","Verser 80 cl de bouillon chaud et cuire 12 min à feu moyen, sans remuer.","Répartir le colin en morceaux, les crevettes et les petits pois, enfoncer légèrement. Couvrir et cuire encore 8 min.","Laisser reposer 5 min sous un torchon, servir avec des quartiers de citron."]'::jsonb, 'Ne pas remuer le riz pendant la cuisson : un peu de riz qui accroche au fond est recherché.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tajine-de-poisson-aux-pommes-de-terre', 'recette', 'Tajine de poisson aux pommes de terre', 'poisson', 'tajine', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, null, true, true, null, array[]::text[], '["Chermoula : mélanger l’ail râpé, le cumin, le paprika, le curcuma, la moitié de la coriandre hachée, le jus d’½ citron, 2 cs d’huile et le sel. Y enrober le poisson.","Couper les pommes de terre en rondelles fines, les carottes en rondelles, les tomates en tranches.","Huiler le fond d’une cocotte ou d’un tajine, étaler les pommes de terre et les carottes, puis les tomates.","Ajouter 15 cl d’eau, couvrir et cuire 20 min à feu doux.","Poser le poisson, les olives et le reste du citron en rondelles. Couvrir et cuire encore 12 min.","Parsemer du reste de coriandre et servir avec le pain, pour la sauce."]'::jsonb, 'La chermoula se prépare la veille : le poisson n’en est que plus parfumé.', true)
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
  (11, 'pain-campagne', 250::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tajine-de-poisson-aux-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-teriyaki-et-nouilles-sautees', 'recette', 'Saumon teriyaki et nouilles sautées', 'poisson', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Sauce : mélanger la sauce soja, le miel, le gingembre et l’ail râpés et 3 cs d’eau.","Cuire les nouilles selon le paquet, les rincer à l’eau froide.","Cuire les pavés de saumon 4 min côté peau dans 1 cs d’huile, puis 2 min de l’autre côté.","Verser la moitié de la sauce et laisser réduire 1 min en arrosant le saumon : il devient laqué.","Dans un wok, faire sauter les légumes 5 min avec le reste d’huile, ajouter les nouilles et le reste de sauce 2 min.","Servir les nouilles avec le saumon, arrosé d’huile de sésame."]'::jsonb, 'Le miel brûle vite : laquer le saumon à feu moyen, pas à feu vif.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lasagnes-saumon-et-epinards', 'recette', 'Lasagnes saumon et épinards', 'poisson', 'lasagnes', 'pâtes', array['automne', 'hiver']::text[], 4, 25, 40, 10, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire décongeler les épinards dans une casserole avec l’ail haché 8 min, puis les presser fortement.","Béchamel : chauffer 3 cs d’huile, ajouter la farine 1 min, puis le lait en fouettant. Cuire 5 min, assaisonner avec la muscade, le sel et le poivre.","Couper le saumon cru en petits cubes.","Préchauffer le four à 180 °C. Huiler le plat, alterner feuilles de lasagnes, épinards, saumon et béchamel sur 3 couches.","Finir par la béchamel et l’emmental.","Cuire 40 min. Laisser reposer 10 min."]'::jsonb, 'Un peu de zeste de citron dans la béchamel relève le saumon. Se congèle en parts.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-poisson-aux-poireaux', 'recette', 'Gratin de poisson aux poireaux', 'poisson', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les pommes de terre en rondelles 12 min à l’eau salée.","Faire fondre les poireaux émincés 10 min dans l’huile, à couvert, avec une pincée de sel.","Sauce : délayer la Maïzena dans le lait froid, ajouter la crème de riz, chauffer en remuant jusqu’à épaississement. Saler et poivrer.","Dans le plat, étaler les pommes de terre, les poireaux, puis le cabillaud en gros morceaux.","Napper de sauce et parsemer de comté.","Gratiner 20 min."]'::jsonb, 'Le poisson cuit dans le gratin : il reste moelleux. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('galettes-de-thon-et-pommes-de-terre', 'recette', 'Galettes de thon et pommes de terre', 'poisson', 'galettes', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, 15, true, true, null, array[]::text[], '["Cuire les pommes de terre épluchées 20 min à l’eau salée, les écraser et laisser tiédir.","Mélanger avec le thon égoutté, les œufs, l’oignon râpé, le persil, le zeste du citron, le paprika, le sel et le poivre.","Former 12 galettes de 2 cm d’épaisseur et les passer dans la chapelure. Les mettre 15 min au frais pour qu’elles se tiennent.","Cuire les haricots verts 8 min à l’eau salée.","Dorer les galettes 4 min de chaque côté dans l’huile à feu moyen.","Servir avec les haricots et des quartiers de citron."]'::jsonb, 'Les galettes se congèlent crues ou cuites. Se mangent aussi froides.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('spaghetti-aux-sardines-et-citron', 'recette', 'Spaghetti aux sardines et citron', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les spaghetti dans l’eau salée. Garder un verre d’eau de cuisson.","Faire dorer la chapelure 2 min à sec dans une poêle, réserver.","Faire revenir l’ail émincé et le piment 1 min dans l’huile des sardines et l’huile d’olive.","Ajouter les tomates cerises coupées en deux, cuire 3 min.","Ajouter les sardines en morceaux (arêtes comprises, elles sont fondantes), le zeste et le jus du citron.","Mélanger avec les pâtes et un peu d’eau de cuisson. Parsemer de persil et de chapelure dorée."]'::jsonb, 'La chapelure dorée remplace le parmesan, comme en Sicile. Les sardines en boîte apportent calcium et oméga-3.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('riz-frit-aux-crevettes', 'recette', 'Riz frit aux crevettes', 'poisson', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire le riz la veille si possible, ou l’étaler pour le refroidir : un riz froid saute sans coller.","Battre les œufs et les cuire en omelette fine dans 1 cs d’huile, couper en lanières.","Faire chauffer le reste d’huile à feu vif dans un wok, faire sauter l’oignon, l’ail et la carotte en petits dés 3 min.","Ajouter les petits pois et les crevettes 2 min.","Ajouter le riz et le faire sauter 5 min en le détachant.","Ajouter la sauce soja, l’omelette et l’huile de sésame, mélanger 1 min."]'::jsonb, 'Parfait pour finir un reste de riz. Ajouter les crevettes cuites à la fin pour qu’elles restent tendres.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chaudree-de-poisson-au-mais', 'recette', 'Chaudrée de poisson au maïs', 'poisson', 'soupe', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Faire revenir le poireau émincé et la carotte en dés 5 min dans l’huile.","Ajouter les pommes de terre en petits cubes, le thym, le paprika, le bouillon et 70 cl d’eau. Cuire 15 min.","Écraser une partie des pommes de terre dans la casserole pour épaissir.","Ajouter le lait, le maïs égoutté et le colin en morceaux. Cuire 6 min à frémissement, sans bouillir.","Saler et poivrer.","Servir dans des bols avec la ciboulette et le pain grillé."]'::jsonb, 'Soupe-repas inspirée de la chowder américaine. Ne pas faire bouillir après avoir ajouté le lait.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'colin', 500::numeric, null, null),
  (1, 'pomme-de-terre', 900::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'poireau', 1::numeric, null, null),
  (4, 'carotte', 200::numeric, null, null),
  (5, 'lait-sans-lactose', 500::numeric, null, null),
  (6, 'bouillon', 1::numeric, null, null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'thym', 0.5::numeric, 'cc', null),
  (9, 'ciboulette', 0.5::numeric, null, null),
  (10, 'pain-campagne', 200::numeric, null, null),
  (11, 'huile-olive', 1::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chaudree-de-poisson-au-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-saumon-et-creme-de-riz', 'recette', 'Pâtes au saumon et crème de riz', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les tagliatelles dans l’eau salée.","Couper le saumon en cubes, les saisir 2 min dans l’huile, réserver.","Faire suer l’échalote émincée 2 min, ajouter les épinards 1 min.","Ajouter la crème de riz, le zeste du citron, sel et poivre. Chauffer 2 min.","Remettre le saumon, ajouter les pâtes et un filet de jus de citron.","Servir avec la ciboulette."]'::jsonb, 'Le saumon ne doit pas recuire dans la sauce : juste le réchauffer.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-en-papillote-et-boulgour-aux-legumes', 'recette', 'Saumon en papillote et boulgour aux légumes', 'poisson', 'roti-four', 'boulgour', array['ete']::text[], 4, 15, 25, null, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 200 °C.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau avec le bouillon.","Couper la courgette en fines rondelles et les tomates cerises en deux.","Sur 4 feuilles de papier cuisson, disposer les légumes, un pavé de saumon, des rondelles de citron, sel, poivre et un filet d’huile. Fermer hermétiquement.","Cuire 15 min.","Mélanger le boulgour avec le basilic et le reste d’huile, servir avec les papillotes ouvertes à table."]'::jsonb, 'Le jus des papillotes parfume le boulgour : le verser dessus.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cabillaud-a-la-tomate-et-aux-pois-chiches', 'recette', 'Cabillaud à la tomate et aux pois chiches', 'poisson', 'mijote', 'légumineuses', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail 4 min dans l’huile dans une sauteuse.","Ajouter le cumin et le paprika 30 s, puis les tomates et les pois chiches égouttés. Saler et cuire 12 min.","Ajouter les épinards jusqu’à ce qu’ils tombent.","Poser le cabillaud dans la sauce, saler et poivrer, couvrir et cuire 8 min à feu doux.","Arroser du jus de citron.","Servir avec le pain, pour saucer."]'::jsonb, 'Avec les pois chiches et le pain, un plat complet, très riche en protéines et en fibres.', true)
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
  (9, 'pain-campagne', 250::numeric, null, null),
  (10, 'huile-olive', 2::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cabillaud-a-la-tomate-et-aux-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-courgettes-au-thon', 'recette', 'Gratin de courgettes au thon', 'poisson', 'gratin', 'riz', array['ete']::text[], 4, 15, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Cuire le riz.","Couper les courgettes en rondelles et les faire revenir 10 min dans l’huile avec l’ail, pour qu’elles rendent leur eau. Saler.","Battre les œufs avec la crème de riz, les herbes, le sel et le poivre.","Mélanger les courgettes et le thon émietté dans le plat, verser l’appareil.","Parsemer d’emmental et cuire 25 min.","Servir avec le riz."]'::jsonb, 'Bien égoutter les courgettes après les avoir poêlées. Se mange tiède ou froid.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('boulettes-de-poisson-sauce-tomate-et-semoule', 'recette', 'Boulettes de poisson sauce tomate et semoule', 'poisson', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, 15, true, true, null, array['mixeur']::text[], '["Mixer brièvement le colin décongelé et bien égoutté avec l’œuf, l’ail, le persil, le zeste du citron, le sel et le poivre. Ajouter la chapelure.","Former 20 boulettes avec les mains mouillées et les mettre 15 min au frais.","Les dorer 5 min dans 2 cs d’huile en les tournant délicatement.","Ajouter le coulis, le cumin et 10 cl d’eau, couvrir et cuire 10 min.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir avec le jus du citron."]'::jsonb, 'Sans mixeur, hacher le poisson au couteau. Les boulettes se congèlent crues.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('couscous-de-poisson', 'recette', 'Couscous de poisson', 'poisson', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, null, true, true, null, array[]::text[], '["Faire revenir l’oignon émincé 4 min dans 2 cs d’huile dans un faitout. Ajouter le concentré, le ras el hanout et le paprika.","Ajouter les carottes et le navet en tronçons et 1,2 L d’eau salée. Cuire 20 min.","Ajouter les courgettes et les pois chiches, cuire 10 min.","Ajouter le poisson en gros morceaux et cuire 6 min à frémissement.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir avec le bouillon et la coriandre."]'::jsonb, 'Ajouter le poisson seulement à la fin pour qu’il ne se défasse pas.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('wok-de-crevettes-aux-legumes-et-riz', 'recette', 'Wok de crevettes aux légumes et riz', 'poisson', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire le riz.","Sauce : sauce soja, miel, jus du citron vert et 2 cs d’eau.","Faire chauffer le wok à feu vif avec l’huile, faire sauter l’ail et le gingembre 30 s.","Ajouter les légumes et les faire sauter 5 min : ils doivent rester croquants.","Ajouter les crevettes et la sauce, mélanger 2 min.","Servir sur le riz avec les cacahuètes concassées."]'::jsonb, 'Des légumes surgelés pour wok gagnent du temps ; les faire sauter encore congelés.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-boulgour-au-saumon-epinards-et-citron', 'recette', 'Bol de boulgour au saumon, épinards et citron', 'poisson', 'bol', 'boulgour', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Couper le saumon en cubes, le saisir 3 min dans 1 cs d’huile, arroser de sauce soja.","Faire revenir les pois chiches égouttés 4 min avec l’ail haché dans 1 cs d’huile.","Vinaigrette : jus et zeste du citron, reste d’huile, sel et poivre.","Mélanger le boulgour avec la vinaigrette et les épinards crus.","Composer les bols : boulgour, pois chiches, saumon."]'::jsonb, 'Bon tiède ou froid, idéal en boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cabillaud-au-paprika-fume-et-pommes-de-terre-roties', 'recette', 'Cabillaud au paprika fumé et pommes de terre rôties', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, 'grande plaque de four', array['four']::text[], '["Préchauffer le four à 210 °C. Couper les pommes de terre en quartiers et l’oignon rouge en lamelles.","Les mélanger avec 3 cs d’huile, l’ail écrasé, la moitié du paprika et le sel. Rôtir 25 min.","Saupoudrer le cabillaud du reste de paprika et l’arroser du reste d’huile.","Le poser sur les pommes de terre avec les tomates cerises, cuire 12 min.","Arroser du jus de citron et parsemer de persil."]'::jsonb, 'Avec du paprika fumé, le goût rappelle le chorizo sans viande.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'cabillaud', 600::numeric, null, null),
  (1, 'pomme-de-terre', 1200::numeric, null, null),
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('moules-a-la-tomate-et-au-chorizo-pates', 'recette', 'Moules à la tomate et au chorizo, pâtes', 'poisson', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 20, 25, null, true, true, null, array[]::text[], '["Gratter et rincer les moules à l’eau froide. Jeter celles qui sont cassées ou qui restent ouvertes quand on tape dessus.","Dans une grande cocotte, faire suer les échalotes émincées dans l’huile 3 min. Ajouter le vin blanc et les moules, couvrir et cuire 5 à 6 min à feu vif en secouant : elles s’ouvrent.","Retirer les moules, filtrer le jus de cuisson. Décortiquer les trois quarts des moules (garder les autres pour la décoration).","Faire revenir le chorizo en petits dés et l’ail 2 min dans la cocotte, ajouter les tomates, le jus des moules filtré et le piment. Laisser réduire 10 min.","Cuire les pâtes. Les égoutter et les mélanger à la sauce avec les moules décortiquées.","Servir avec les moules entières et le persil."]'::jsonb, 'Décortiquées, les moules se réchauffent bien. Le jus des moules est salé : ne pas saler la sauce.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('mouclade-au-curry-et-riz', 'recette', 'Mouclade au curry et riz', 'poisson', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array[]::text[], '["Nettoyer les moules. Cuire le riz.","Faire suer 1 échalote dans l’huile, ajouter le vin et les moules, couvrir et cuire 5 min à feu vif. Filtrer le jus.","Décortiquer la moitié des moules pour que ce soit plus facile à manger et à réchauffer.","Dans une casserole, faire suer les 2 autres échalotes et l’ail, ajouter le curry et le curcuma 30 s.","Verser 25 cl de jus de moules, la crème de riz et la Maïzena délayée dans un peu d’eau. Cuire 3 min jusqu’à ce que la sauce nappe.","Ajouter toutes les moules, réchauffer 1 min, poivrer et parsemer de persil. Servir avec le riz."]'::jsonb, 'Spécialité charentaise. Les moules sont riches en fer et en protéines pour très peu de calories.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('encornets-a-la-tomate-riz-pilaf', 'recette', 'Encornets à la tomate, riz pilaf', 'poisson', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 45, null, true, true, null, array[]::text[], '["Faire décongeler les encornets dans une passoire, les éponger.","Faire revenir l’oignon et l’ail hachés 4 min dans 2 cs d’huile. Ajouter les encornets et cuire 3 min à feu vif.","Déglacer au vin blanc, ajouter les tomates, le paprika fumé, les herbes et le piment. Couvrir et mijoter 35 min à feu doux : les encornets doivent devenir tendres (une cuisson moyenne les rend caoutchouteux, une longue les attendrit).","Riz pilaf : faire revenir le riz 2 min dans le reste d’huile, verser 45 cl d’eau bouillante avec le bouillon, couvrir et cuire 12 min.","Ajouter les olives aux encornets 5 min avant la fin. Servir avec le riz et le persil."]'::jsonb, 'Les encornets se cuisent soit très vite (2 min), soit longtemps (35 min et plus). Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('encornets-sautes-a-l-ail-et-au-persil-orzo-au-citron', 'recette', 'Encornets sautés à l’ail et au persil, orzo au citron', 'poisson', 'poelee', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire l’orzo 9 min dans l’eau bouillante salée, l’égoutter et le mélanger avec le zeste d’1 citron et 1 cs d’huile.","Faire sauter la courgette en dés et les tomates cerises 5 min dans 1 cs d’huile, saler et ajouter à l’orzo.","Bien éponger les encornets (sinon ils bouillent au lieu de dorer).","Chauffer 3 cs d’huile dans une grande poêle à feu très vif. Saisir les encornets 2 min sans les remuer, puis ajouter l’ail haché et le piment et cuire encore 1 min.","Hors du feu, ajouter le persil haché et le jus d’1 citron. Saler.","Servir sur l’orzo avec des quartiers du 2e citron."]'::jsonb, 'Cuisson express à feu très vif : 3 min maximum. Au réchauffage, juste tiédir.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('fideua-aux-crevettes-et-encornets', 'recette', 'Fideuà aux crevettes et encornets', 'poisson', 'riz-plat', 'pâtes', array['printemps', 'ete']::text[], 4, 20, 30, null, true, true, null, array[]::text[], '["Casser les spaghetti en morceaux de 3 cm. Les faire dorer 4 min dans 2 cs d’huile dans une grande poêle en remuant. Réserver.","Saisir les crevettes et les encornets 2 min à feu vif dans 1 cs d’huile, réserver.","Faire revenir l’oignon et l’ail hachés 4 min, ajouter les tomates râpées (ou en petits dés), le paprika et le curcuma, cuire 5 min.","Ajouter les pâtes, mélanger, verser 80 cl de bouillon chaud. Cuire 10 min à feu moyen sans remuer, jusqu’à absorption.","Répartir les fruits de mer et les petits pois sur le dessus, couvrir et cuire 4 min.","Servir avec le persil et des quartiers de citron."]'::jsonb, 'La cousine catalane de la paella, avec des pâtes. Les bords un peu grillés au fond de la poêle sont les meilleurs.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('spaghetti-aux-crevettes-courgettes-et-citron', 'recette', 'Spaghetti aux crevettes, courgettes et citron', 'poisson', 'pates', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire les spaghetti dans l’eau bouillante salée. Garder un verre d’eau de cuisson.","Râper les courgettes en gros (ou les tailler en fines lamelles).","Saisir les crevettes 2 min de chaque côté dans 2 cs d’huile avec l’ail émincé et le piment. Réserver.","Dans la même poêle, faire sauter les courgettes et les tomates cerises coupées en deux 4 min avec le reste d’huile.","Ajouter les pâtes, les crevettes, le zeste et le jus du citron et un peu d’eau de cuisson. Mélanger 1 min.","Servir avec le basilic."]'::jsonb, 'Des crevettes crues donnent un bien meilleur résultat que des crevettes cuites, qui durcissent.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-rouge-de-crevettes-a-l-ananas', 'recette', 'Curry rouge de crevettes à l’ananas', 'poisson', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire le riz.","Faire revenir la pâte de curry 1 min dans l’huile, ajouter un tiers du lait de coco et cuire 2 min.","Ajouter le reste du lait de coco, 10 cl d’eau, la sauce poisson et les haricots verts. Cuire 8 min.","Ajouter l’ananas en morceaux et les tomates cerises, cuire 3 min.","Ajouter les crevettes et cuire 3 min seulement : elles deviennent roses.","Ajouter le jus du citron vert et le basilic. Servir avec le riz."]'::jsonb, 'L’ananas adoucit le piquant de la pâte de curry rouge.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('udon-sautes-aux-crevettes-et-legumes', 'recette', 'Udon sautés aux crevettes et légumes', 'poisson', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 10, null, true, true, null, array[]::text[], '["Plonger les udon 1 min dans l’eau bouillante pour les détacher, égoutter.","Émincer le chou chinois, la carotte en julienne et les champignons.","Saisir les crevettes 2 min dans le wok très chaud avec 1 cs d’huile, réserver.","Faire sauter l’ail, le gingembre, la carotte et les champignons 3 min, puis le chou 2 min.","Ajouter les udon, la sauce soja, la sauce hoisin et 3 cs d’eau. Mélanger 2 min.","Remettre les crevettes, ajouter l’huile de sésame, l’oignon nouveau et le sésame."]'::jsonb, 'Les udon sont des nouilles épaisses de blé, très moelleuses. On les trouve précuites au rayon asiatique.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'udon', 800::numeric, null, null),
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('brochettes-de-crevettes-salade-de-riz-a-la-mangue', 'recette', 'Brochettes de crevettes, salade de riz à la mangue', 'poisson', 'brochettes', 'riz', array['ete']::text[], 4, 25, 15, null, true, true, null, array[]::text[], '["Cuire le riz, l’étaler sur une plaque pour qu’il refroidisse vite.","Mariner les crevettes 15 min avec l’ail râpé, le zeste et le jus d’1 citron vert, le paprika et 2 cs d’huile.","Couper la mangue et le concombre en dés, l’oignon rouge en fines lamelles.","Vinaigrette : jus de 2 citrons verts, sauce poisson, 2 cs d’huile.","Mélanger le riz froid, la mangue, le concombre, l’oignon, la coriandre et la vinaigrette.","Enfiler les crevettes sur des piques et les cuire 2 min de chaque côté à la poêle-gril. Servir sur la salade avec les cacahuètes."]'::jsonb, 'Les brochettes se mangent tièdes ou froides : idéal pour la boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poke-bowl-au-saumon-snacke-mangue-et-edamame', 'recette', 'Poke bowl au saumon snacké, mangue et edamame', 'poisson', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 15, null, true, false, null, array[]::text[], '["Cuire le riz. Le mélanger encore chaud avec le vinaigre de riz, le sucre et le sel, puis le laisser tiédir.","Cuire les edamame 4 min à l’eau bouillante, les rafraîchir.","Couper le saumon en cubes de 2 cm. Les saisir 1 min de chaque côté dans une poêle très chaude, puis les arroser de 2 cs de sauce soja et les enrober de sésame.","Couper la mangue, l’avocat et le concombre en dés, râper la carotte.","Sauce : 2 cs de sauce soja, l’huile de sésame et 1 cs d’eau.","Composer les bols : riz, saumon, légumes et fruits en petits tas, sauce, oignon nouveau."]'::jsonb, 'Pour la boîte à lunch, couper l’avocat le matin même avec un filet de citron.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-a-l-unilaterale-poireaux-fondants-et-pommes-de-terre', 'recette', 'Saumon à l’unilatérale, poireaux fondants et pommes de terre', 'poisson', 'poelee', 'pommes de terre', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Cuire les pommes de terre à la vapeur ou à l’eau salée 20 min.","Émincer les poireaux et les faire fondre 15 min à couvert dans 1 cs d’huile avec une pincée de sel et 3 cs d’eau.","Ajouter la crème de riz et la moutarde à l’ancienne aux poireaux, cuire 3 min.","Saler les pavés côté peau. Les cuire uniquement côté peau 8 à 10 min dans 2 cs d’huile à feu moyen : la chair cuit doucement par le dessous et le dessus reste nacré.","Servir le saumon sur les poireaux avec les pommes de terre, l’aneth et un filet de citron."]'::jsonb, 'La cuisson à l’unilatérale donne une peau croustillante et une chair moelleuse. Au réchauffage, quelques secondes au micro-ondes suffisent.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-pates-au-saumon-et-brocoli', 'recette', 'Gratin de pâtes au saumon et brocoli', 'poisson', 'gratin', 'pâtes', array['automne', 'hiver']::text[], 4, 20, 25, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les pâtes 3 min de moins que sur le paquet, ajouter le brocoli en fleurettes pour les 3 dernières minutes. Égoutter.","Béchamel : chauffer l’huile, ajouter la farine, remuer 1 min, puis verser le lait en fouettant. Cuire 5 min. Ajouter la moutarde, la muscade, le sel, le poivre et l’aneth.","Couper le saumon cru en cubes.","Mélanger les pâtes, le brocoli, le saumon et la béchamel, verser dans le plat.","Parsemer d’emmental et cuire 20 à 25 min."]'::jsonb, 'Le saumon cuit dans le gratin et reste moelleux. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quiche-au-saumon-epinards-et-aneth', 'recette', 'Quiche au saumon, épinards et aneth', 'poisson', 'quiche', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 40, null, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte et la piquer.","Faire tomber les épinards 2 min à la poêle avec 1 cs d’huile, les presser.","Couper le saumon en dés.","Battre les œufs, le lait, la crème de riz, l’aneth, la muscade, le sel et le poivre.","Répartir les épinards et le saumon sur la pâte, verser l’appareil. Cuire 40 min.","Servir tiède avec la salade assaisonnée."]'::jsonb, 'Se mange chaude ou froide. Conservation : 2 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-pates-au-saumon-fume-concombre-et-aneth', 'recette', 'Salade de pâtes au saumon fumé, concombre et aneth', 'poisson', 'salade', 'pâtes', array['ete']::text[], 4, 20, 10, null, true, false, null, array[]::text[], '["Cuire les pâtes, les rincer à l’eau froide. Cuire les petits pois 4 min avec les pâtes.","Cuire les œufs 9 min, les refroidir et les écaler.","Couper le concombre en dés, les radis en rondelles, le saumon en lanières.","Sauce : mélanger le yaourt au soja, le jus du citron, la moutarde, l’huile, l’aneth haché, sel et poivre.","Mélanger les pâtes, les légumes, le saumon et la sauce. Ajouter les œufs en quartiers."]'::jsonb, 'Les pâtes complètes apportent des fibres et tiennent bien au frigo. Salade de boîte à lunch idéale.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('truite-en-papillote-fenouil-et-orange-boulgour', 'recette', 'Truite en papillote, fenouil et orange, boulgour', 'poisson', 'papillote', 'boulgour', array['automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C.","Émincer finement les fenouils, les faire revenir 8 min dans 2 cs d’huile avec une pincée de sel.","Découper 4 grandes feuilles de papier cuisson. Poser du fenouil au centre, un morceau de truite, 2 rondelles d’orange, des olives, du thym, sel, poivre et un filet d’huile.","Fermer les papillotes hermétiquement et cuire 15 min.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée, ajouter le jus de la 2e orange et le persil.","Ouvrir les papillotes à table et servir avec le boulgour."]'::jsonb, 'La truite remplace le saumon pour moins cher, avec autant d’oméga-3.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('truite-aux-amandes-pommes-vapeur-et-haricots-verts', 'recette', 'Truite aux amandes, pommes vapeur et haricots verts', 'poisson', 'poelee', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Cuire les pommes de terre à la vapeur 20 min et les haricots verts 8 min à l’eau salée.","Saler, poivrer et fariner légèrement la truite.","La cuire 3 min côté peau puis 2 min de l’autre dans 2 cs d’huile à feu moyen-vif. Réserver au chaud.","Dans la même poêle, faire dorer les amandes 2 min dans le reste d’huile. Ajouter le jus du citron et le persil.","Napper la truite des amandes et servir avec les légumes."]'::jsonb, 'Version sans beurre du classique ; l’huile d’olive et le citron font une sauce très parfumée.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('maquereaux-grilles-lentilles-vertes-a-la-moutarde', 'recette', 'Maquereaux grillés, lentilles vertes à la moutarde', 'poisson', 'grillade', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Cuire les lentilles rincées 25 min dans 3 fois leur volume d’eau avec la carotte en dés, l’oignon coupé en deux et le laurier. Saler en fin de cuisson.","Vinaigrette : échalote hachée, moutarde, vinaigre, 3 cs d’huile, sel et poivre.","Égoutter les lentilles, retirer l’oignon et le laurier, mélanger encore tièdes avec la vinaigrette et le persil.","Entailler la peau des maquereaux, saler. Les cuire 3 min côté peau dans 1 cs d’huile très chaude, puis 1 min de l’autre côté.","Servir les filets sur les lentilles avec des quartiers de citron."]'::jsonb, 'Le maquereau est un des poissons les plus riches en oméga-3 et l’un des moins chers.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('maquereaux-au-four-moutarde-et-pommes-de-terre', 'recette', 'Maquereaux au four, moutarde et pommes de terre', 'poisson', 'roti-four', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 210 °C. Couper les pommes de terre en rondelles de 5 mm et les oignons en quartiers.","Les mélanger avec l’huile, le thym, le sel et le poivre dans un grand plat. Cuire 20 min.","Badigeonner la chair des maquereaux de moutarde.","Poser les filets sur les pommes de terre avec les tomates cerises et des rondelles de citron. Cuire encore 12 min.","Parsemer de persil."]'::jsonb, 'La moutarde équilibre le goût prononcé du maquereau.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-completes-au-maquereau-tomates-et-capres', 'recette', 'Pâtes complètes au maquereau, tomates et câpres', 'poisson', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire les pâtes.","Faire revenir l’ail émincé et le piment 1 min dans l’huile, ajouter les tomates et cuire 10 min.","Ajouter les câpres, les olives et le zeste du citron.","Égoutter le maquereau et l’émietter grossièrement dans la sauce, chauffer 2 min sans trop remuer.","Mélanger avec les pâtes, le jus du citron et le persil."]'::jsonb, 'Recette de placard, très économique et riche en oméga-3. Les câpres et le maquereau salent : goûter avant de saler.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-pommes-de-terre-sardines-et-oignon-rouge', 'recette', 'Salade de pommes de terre, sardines et oignon rouge', 'poisson', 'salade', 'pommes de terre', array['printemps', 'ete']::text[], 4, 20, 20, null, true, false, null, array[]::text[], '["Cuire les pommes de terre en morceaux 15 min à l’eau salée, les haricots verts 8 min, les œufs 9 min.","Vinaigrette : moutarde, vinaigre, huile, sel et poivre. Y faire mariner l’oignon rouge émincé 10 min.","Mélanger les pommes de terre encore tièdes avec la vinaigrette (elles l’absorbent mieux).","Ajouter les haricots verts, les tomates cerises coupées et le persil.","Disposer les sardines égouttées et les œufs en quartiers par-dessus."]'::jsonb, 'Les sardines en boîte apportent calcium (arêtes comprises) et oméga-3.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-nicoise', 'recette', 'Salade niçoise', 'poisson', 'salade', 'pommes de terre', array['ete']::text[], 4, 25, 15, null, true, false, null, array[]::text[], '["Cuire les pommes de terre en morceaux 15 min, les haricots verts 8 min et les œufs 9 min.","Vinaigrette : ail râpé, moutarde, vinaigre, huile, sel et poivre.","Couper les tomates en quartiers, l’oignon en fines rondelles.","Disposer la salade, les pommes de terre, les haricots, les tomates, le thon émietté, les olives et les œufs.","Arroser de vinaigrette et parsemer de basilic."]'::jsonb, 'Version « boîte à lunch » avec pommes de terre et haricots verts. Vinaigrette à part.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-toscane-de-haricots-blancs-au-thon', 'recette', 'Salade toscane de haricots blancs au thon', 'poisson', 'salade', 'haricots', array['printemps', 'ete']::text[], 4, 15, 0, null, true, false, null, array[]::text[], '["Rincer et égoutter les haricots.","Émincer finement l’oignon rouge et le céleri, couper les tomates en deux.","Vinaigrette : jus du citron, 3 cs d’huile, romarin, sel et poivre.","Mélanger les haricots, l’oignon, le céleri, les tomates, le thon émietté et la vinaigrette. Laisser reposer 10 min.","Griller les tranches de pain, les frotter d’ail et les arroser du reste d’huile.","Servir sur la roquette avec le pain."]'::jsonb, 'Sans cuisson. Meilleure après quelques heures au frigo : parfaite pour le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poisson-pane-au-four-frites-de-patate-douce-et-petits-pois-a-la-menthe', 'recette', 'Poisson pané au four, frites de patate douce et petits pois à la menthe', 'poisson', 'roti-four', 'patate douce', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, null, true, true, null, array['four']::text[], '["Préchauffer le four à 220 °C. Couper les patates douces en frites, les mélanger avec 2 cs d’huile et ½ cc de sel, cuire 30 min sur une plaque.","Couper le poisson en bâtonnets, saler et poivrer. Les passer dans la farine, l’œuf battu puis la chapelure mélangée au paprika.","Les poser sur une plaque, arroser du reste d’huile et cuire 15 min, en les retournant à mi-cuisson.","Cuire les petits pois 5 min, les écraser grossièrement avec la menthe, un filet de citron et du sel.","Sauce : yaourt au soja, câpres hachées et jus d’½ citron.","Servir le poisson avec les frites, les petits pois et la sauce."]'::jsonb, 'Version maison des bâtonnets de poisson, cuite au four. Bien décongeler et éponger le poisson.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lieu-noir-sauce-vierge-semoule-et-courgettes', 'recette', 'Lieu noir sauce vierge, semoule et courgettes', 'poisson', 'poelee', 'semoule', array['ete']::text[], 4, 20, 15, null, true, true, null, array[]::text[], '["Sauce vierge : couper les tomates en petits dés, ajouter l’échalote hachée, le basilic ciselé, les olives, le jus du citron, 4 cs d’huile, sel et poivre. Laisser reposer.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile.","Faire sauter les courgettes en dés 6 min avec une pincée de sel, les mélanger à la semoule.","Saler le poisson, le cuire 3 min de chaque côté dans le reste d’huile.","Servir le poisson sur la semoule, nappé de sauce vierge."]'::jsonb, 'La sauce vierge se fait 30 min à l’avance : elle n’en est que meilleure.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-de-poisson-au-lait-de-coco-et-patate-douce', 'recette', 'Curry de poisson au lait de coco et patate douce', 'poisson', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans l’huile. Ajouter les épices 1 min.","Ajouter la patate douce en cubes de 2 cm, les tomates et le lait de coco. Saler et cuire 15 min.","Cuire le riz.","Ajouter le poisson en gros morceaux et les épinards, cuire 6 min à feu doux sans trop remuer pour ne pas casser le poisson.","Ajouter le jus du citron vert et la coriandre."]'::jsonb, 'Le lieu noir est ferme et pas cher, parfait pour les currys. Le cabillaud marche aussi.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tacos-de-poisson-chou-rouge-et-sauce-citron-vert', 'recette', 'Tacos de poisson, chou rouge et sauce citron vert', 'poisson', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 10, null, true, true, null, array[]::text[], '["Salade : émincer très finement le chou rouge, râper la carotte, mélanger avec le jus d’1 citron vert et une pincée de sel.","Sauce : yaourt au soja, zeste et jus d’1 citron vert, coriandre hachée, sel.","Couper le poisson en morceaux, saler, les rouler dans la farine mélangée au cumin et au paprika fumé.","Les cuire 2 min de chaque côté dans l’huile chaude.","Réchauffer les tortillas, couper l’avocat en lamelles.","Garnir : salade de chou, poisson, avocat, sauce et un filet de citron vert."]'::jsonb, 'Le lendemain, réchauffer le poisson à la poêle et monter les tacos au moment de manger.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('merlu-en-sauce-verte-pommes-de-terre', 'recette', 'Merlu en sauce verte, pommes de terre', 'poisson', 'mijote', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Éplucher les pommes de terre, les couper en rondelles épaisses et les cuire 15 min à l’eau salée.","Dans une sauteuse, faire revenir l’ail émincé dans l’huile à feu doux 2 min sans colorer.","Ajouter la farine, remuer, puis le vin blanc et 20 cl d’eau avec le bouillon. Cuire 3 min en remuant : la sauce épaissit.","Ajouter le merlu en morceaux, les petits pois et les pommes de terre égouttées. Couvrir et cuire 8 min à feu doux en secouant la sauteuse de temps en temps.","Ajouter beaucoup de persil haché et le jus du citron."]'::jsonb, 'Recette basque (« merluza en salsa verde »). Secouer la poêle plutôt que remuer pour garder le poisson entier.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cabillaud-au-gingembre-en-papillote-riz-et-pak-choi', 'recette', 'Cabillaud au gingembre en papillote, riz et pak choï', 'poisson', 'papillote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Cuire le riz.","Couper le gingembre en fins bâtonnets, l’ail en lamelles et l’oignon nouveau en tronçons.","Poser chaque morceau de cabillaud sur une feuille de papier cuisson, ajouter gingembre, ail, oignon, 1 cs de sauce soja et quelques gouttes d’huile de sésame. Fermer.","Cuire 12 à 15 min.","Pendant ce temps, faire sauter les pak choïs coupés en quatre 4 min dans l’huile neutre avec 2 cs d’eau.","Servir avec le riz, la coriandre et le citron vert."]'::jsonb, 'Cuisson vapeur douce, très peu de matière grasse : un des plats les plus légers de la base.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('kedgeree-riz-au-haddock-curry-et-oeufs', 'recette', 'Kedgeree (riz au haddock, curry et œufs)', 'poisson', 'riz-plat', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Pocher le haddock 8 min dans le lait et 20 cl d’eau avec le laurier, sans bouillir. L’égoutter en gardant le liquide, l’effeuiller.","Cuire les œufs 8 min, les écaler.","Faire revenir l’oignon haché dans l’huile 5 min, ajouter le curry et le curcuma 1 min.","Ajouter le riz, remuer, puis 50 cl du liquide de pochage. Couvrir et cuire 12 min.","Ajouter les petits pois et le haddock, réchauffer 3 min.","Servir avec les œufs en quartiers, le persil et le citron."]'::jsonb, 'Plat anglo-indien. Le haddock est fumé et salé : ne pas ajouter de sel.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-de-poisson-facon-bouillabaisse-croutons-a-l-ail', 'recette', 'Soupe de poisson façon bouillabaisse, croûtons à l’ail', 'poisson', 'soupe', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, le poireau et le fenouil émincés 6 min dans 2 cs d’huile, ajouter 2 gousses d’ail.","Ajouter les tomates, le curcuma (il remplace le safran), le paprika, une bande de zeste d’orange, le bouillon et 1,2 L d’eau. Cuire 15 min.","Ajouter les pommes de terre en rondelles fines et cuire 12 min.","Ajouter le poisson en morceaux et les crevettes, cuire 5 min à frémissement.","Griller le pain, le frotter avec la dernière gousse d’ail et l’arroser du reste d’huile.","Servir la soupe brûlante avec les croûtons."]'::jsonb, 'Version de semaine de la bouillabaisse, avec des poissons surgelés. Ne pas faire bouillir fort une fois le poisson ajouté.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-thaie-aux-crevettes-et-nouilles-tom-yum', 'recette', 'Soupe thaïe aux crevettes et nouilles (tom yum)', 'poisson', 'soupe', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Porter à ébullition 1,5 L d’eau avec le bouillon, la citronnelle écrasée et le gingembre tranché. Laisser infuser 10 min.","Ajouter le concentré, les champignons émincés et le piment, cuire 5 min.","Ajouter les tomates cerises, la sauce poisson et la cassonade.","Faire tremper les nouilles selon le paquet, les répartir dans les bols.","Ajouter les crevettes au bouillon et cuire 3 min. Hors du feu, ajouter le jus des citrons verts. Goûter : piquant, acide et salé.","Verser sur les nouilles et ajouter beaucoup de coriandre."]'::jsonb, 'Pour la boîte à lunch, garder les nouilles à part et réchauffer le bouillon seul.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'crevettes-crues', 400::numeric, null, null),
  (1, 'nouilles-riz', 400::numeric, null, null),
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('poisson-a-la-chermoula-carottes-et-pois-chiches-rotis', 'recette', 'Poisson à la chermoula, carottes et pois chiches rôtis', 'poisson', 'roti-four', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, null, true, true, null, array['four']::text[], '["Chermoula : hacher finement la coriandre et le persil, ajouter l’ail râpé, le cumin, le paprika, le jus d’1 citron, 4 cs d’huile et ½ cc de sel.","Préchauffer le four à 210 °C. Couper les carottes en bâtonnets et l’oignon en quartiers, les mélanger avec les pois chiches égouttés, 2 cs d’huile, la moitié de la chermoula et le reste de sel. Rôtir 20 min.","Badigeonner le poisson du reste de chermoula.","Le poser sur les légumes et cuire encore 12 min.","Préparer la semoule avec le même volume d’eau bouillante salée.","Servir avec des quartiers du 2e citron."]'::jsonb, 'La chermoula est une marinade marocaine aux herbes ; elle se garde 3 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dahl-de-lentilles-corail-au-saumon', 'recette', 'Dahl de lentilles corail au saumon', 'poisson', 'dahl', 'riz', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans 1 cs d’huile, ajouter les épices 1 min.","Ajouter les lentilles rincées, les tomates, le lait de coco et 50 cl d’eau. Saler et cuire 20 min en remuant.","Cuire le riz.","Saisir le saumon en cubes 1 min par face dans le reste d’huile.","Ajouter les épinards au dahl, puis poser le saumon dessus 3 min à couvert.","Ajouter le jus du citron et servir avec le riz."]'::jsonb, 'Les lentilles complètent les protéines du saumon : plat très rassasiant.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('frittata-au-saumon-fume-et-pommes-de-terre', 'recette', 'Frittata au saumon fumé et pommes de terre', 'poisson', 'omelette', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array['four']::text[], '["Cuire les pommes de terre en rondelles 10 min à l’eau salée.","Les faire dorer 5 min dans 2 cs d’huile avec l’oignon émincé, dans une poêle allant au four. Ajouter les épinards 1 min.","Battre les œufs avec l’aneth et le poivre, ajouter le saumon en lanières.","Verser sur les légumes, cuire 8 min à feu doux à couvert.","Finir 5 min sous le gril du four pour dorer le dessus (ou retourner sur une assiette et cuire 3 min).","Servir en parts avec la salade assaisonnée et le pain."]'::jsonb, 'Se mange chaude ou froide. Le saumon fumé est salé : peu de sel dans les œufs.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'saumon-fume', 120::numeric, null, null),
  (2, 'pomme-de-terre', 800::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'epinards-frais', 100::numeric, null, null),
  (5, 'aneth', 0.5::numeric, null, null),
  (6, 'salade', 1::numeric, null, null),
  (7, 'vinaigre', 1::numeric, 'cs', null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'pain-campagne', 150::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'poivre', 0.5::numeric, 'cc', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'frittata-au-saumon-fume-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pizza-au-thon-oignon-rouge-et-olives', 'recette', 'Pizza au thon, oignon rouge et olives', 'poisson', 'pizza', 'pâte', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque dedans.","Mélanger le coulis avec l’origan et 1 cs d’huile.","Étaler les pâtes, napper de sauce, répartir le thon émietté, l’oignon en fines lamelles, les olives, les câpres et la mozzarella égouttée.","Cuire 12 à 15 min sur la plaque chaude.","Ajouter la roquette et un filet d’huile."]'::jsonb, 'Le lendemain, réchauffer les parts à la poêle à couvert : la pâte redevient croustillante.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('moqueca-ragout-bresilien-de-poisson-au-lait-de-coco', 'recette', 'Moqueca (ragoût brésilien de poisson au lait de coco)', 'poisson', 'mijote', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 25, null, true, true, null, array[]::text[], '["Mariner le poisson en morceaux et les crevettes avec le jus d’1 citron vert, l’ail râpé et ½ cc de sel 15 min.","Dans une cocotte, faire revenir un oignon émincé 4 min dans l’huile avec le paprika et le cumin.","Disposer en couches les rondelles de l’autre oignon et des tomates, puis le poisson et les crevettes.","Verser le lait de coco, ajouter le piment, couvrir et cuire 15 min à feu doux sans remuer.","Cuire le riz.","Ajouter le jus du 2e citron vert et la coriandre. Servir avec le riz."]'::jsonb, 'Traditionnellement faite avec de l’huile de palme ; le paprika lui donne la même couleur.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('orzo-aux-crevettes-tomate-et-feta-au-four', 'recette', 'Orzo aux crevettes, tomate et feta au four', 'poisson', 'gratin', 'pâtes', array['printemps', 'ete']::text[], 4, 15, 30, null, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C.","Dans une sauteuse allant au four, faire revenir l’oignon et l’ail hachés 4 min dans l’huile. Ajouter l’orzo et remuer 1 min.","Ajouter les tomates, l’origan, le piment, le bouillon émietté et 50 cl d’eau. Cuire 8 min en remuant.","Ajouter les épinards et les crevettes en les enfonçant un peu, émietter la feta par-dessus.","Enfourner 12 min.","Ajouter le zeste du citron et le persil."]'::jsonb, 'Inspiré du youvetsi grec. Tout cuit dans un seul plat.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('saumon-roti-miel-moutarde-petit-epeautre-et-brocoli', 'recette', 'Saumon rôti miel-moutarde, petit épeautre et brocoli', 'poisson', 'roti-four', 'épeautre', array['automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array['four']::text[], '["Cuire le petit épeautre 30 à 35 min dans 3 fois son volume d’eau salée.","Préchauffer le four à 200 °C.","Mélanger le miel, la moutarde et la sauce soja. En badigeonner le saumon.","Mettre le brocoli en fleurettes sur une plaque avec 2 cs d’huile et le sel, enfourner 8 min.","Ajouter le saumon sur la plaque et cuire encore 12 min.","Mélanger l’épeautre avec le jus du citron et le reste d’huile. Servir avec le saumon, le brocoli et les amandes grillées."]'::jsonb, 'Le petit épeautre se cuit à l’avance et se garde 4 jours au frigo.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gnocchis-au-saumon-epinards-et-creme-de-riz', 'recette', 'Gnocchis au saumon, épinards et crème de riz', 'poisson', 'poelee', 'gnocchis', array['automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Faire dorer les gnocchis 6 min dans 1 cs d’huile à feu moyen-vif. Réserver.","Saisir le saumon en cubes 2 min dans le reste d’huile, réserver.","Faire revenir l’ail 30 s, ajouter les épinards et laisser tomber 1 min.","Ajouter la crème de riz, le zeste du citron, le sel et le poivre, cuire 2 min.","Remettre les gnocchis et le saumon, mélanger délicatement. Ajouter le parmesan, l’aneth et un filet de citron."]'::jsonb, 'Prêt en 25 min. Les gnocchis dorés à la poêle sans précuisson sont plus savoureux.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('galettes-de-sarrasin-au-saumon-fume-et-poireaux', 'recette', 'Galettes de sarrasin au saumon fumé et poireaux', 'poisson', 'galettes', 'sarrasin', array['automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Faire fondre les poireaux émincés 12 min à couvert dans 1 cs d’huile. Ajouter la crème de riz, le zeste de citron, sel et poivre.","Chauffer une galette dans une grande poêle huilée. Étaler des poireaux, casser un œuf au centre (pour 4 galettes) ou parsemer de saumon (pour les 2 autres).","Cuire 3 min à couvert jusqu’à ce que le blanc soit pris.","Ajouter le saumon fumé en lanières et l’aneth, replier les bords.","Servir avec la salade et un filet de citron."]'::jsonb, '6 galettes pour 4 portions. Le lendemain, réchauffer à la poêle à couvert.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-de-pois-chiches-et-epinards', 'recette', 'Curry de pois chiches et épinards', 'vegetarien', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, null, true, true, null, array[]::text[], '["Mettre le riz à cuire. Faire décongeler les épinards 5 min dans une casserole et les égoutter.","Faire fondre l’oignon émincé 5 min dans l’huile. Ajouter l’ail, le gingembre râpé, le curry et le garam masala, remuer 1 min.","Ajouter les tomates et le lait de coco, saler, et laisser mijoter 10 min à découvert.","Ajouter les pois chiches égouttés et rincés et les épinards, cuire encore 10 min : la sauce doit napper.","Écraser quelques pois chiches à la fourchette dans la sauce pour l’épaissir.","Goûter et servir avec le riz."]'::jsonb, 'Un filet de citron à la fin réveille les épices. Se congèle très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dahl-de-lentilles-corail', 'recette', 'Dahl de lentilles corail', 'vegetarien', 'dahl', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, null, true, true, null, array[]::text[], '["Rincer les lentilles corail jusqu’à ce que l’eau soit presque claire. Mettre le riz à cuire.","Faire revenir l’oignon 5 min dans l’huile, ajouter l’ail, le gingembre et les épices, remuer 1 min.","Ajouter les lentilles, les tomates, le lait de coco et 50 cl d’eau. Saler.","Cuire 20 min à feu doux en remuant souvent : les lentilles doivent se défaire en purée.","Ajouter les épinards et le jus du citron, mélanger jusqu’à ce qu’ils tombent.","Servir avec le riz."]'::jsonb, 'Le dahl épaissit en refroidissant : le détendre avec un peu d’eau au réchauffage. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chili-sin-carne', 'recette', 'Chili sin carne', 'vegetarien', 'chili', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Mettre le riz à cuire. Râper la carotte.","Faire revenir les oignons et l’ail 5 min dans l’huile, ajouter la carotte 3 min.","Ajouter les épices et remuer 1 min, puis les lentilles rincées, les tomates et 50 cl d’eau.","Cuire 25 min à feu doux : les lentilles doivent être tendres.","Ajouter les haricots rouges et le maïs égouttés, saler et cuire 10 min à découvert.","Goûter, ajuster le piment et servir avec le riz."]'::jsonb, 'Les lentilles donnent la texture de la viande hachée. Servir avec avocat ou yaourt au soja. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lasagnes-aux-legumes-du-soleil', 'recette', 'Lasagnes aux légumes du soleil', 'vegetarien', 'lasagnes', 'pâtes', array['ete']::text[], 4, 30, 45, 10, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Couper courgettes et aubergines en petits dés. Les faire revenir 15 min dans 2 cs d’huile avec l’oignon et l’ail, à feu moyen, jusqu’à ce qu’ils soient tendres. Ajouter le coulis, saler et cuire 5 min.","Béchamel : chauffer 4 cs d’huile, ajouter la farine 1 min, verser le lait en fouettant. Cuire 5 min, saler et poivrer.","Préchauffer le four à 180 °C.","Alterner lasagnes, légumes et béchamel sur 3 couches, en commençant par un peu de légumes.","Finir par la béchamel, la mozzarella en morceaux et le parmesan. Cuire 40 min.","Laisser reposer 10 min et parsemer de basilic."]'::jsonb, 'Bien cuire les légumes avant pour qu’ils ne rendent pas d’eau. Se congèle en parts.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-dauphinois-et-salade-de-lentilles', 'recette', 'Gratin dauphinois et salade de lentilles', 'vegetarien', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 60, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 160 °C. Éplucher les pommes de terre et les couper en rondelles de 3 mm, sans les rincer (l’amidon lie le gratin).","Les cuire 10 min dans le lait avec 1 gousse d’ail écrasée, la muscade, le sel et le poivre, en remuant délicatement.","Frotter le plat avec la 2e gousse d’ail. Verser les pommes de terre et leur lait, ajouter la crème de riz et le comté.","Cuire 50 min : le dessus doit être doré et une lame doit s’enfoncer sans résistance.","Cuire les lentilles 25 min dans 3 fois leur volume d’eau, saler à la fin et égoutter.","Assaisonner les lentilles tièdes avec l’échalote hachée, la moutarde, le vinaigre et l’huile."]'::jsonb, 'Les lentilles apportent les protéines qui manquent au gratin. Le gratin se réchauffe très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quiche-aux-poireaux-et-au-chevre', 'recette', 'Quiche aux poireaux et au chèvre', 'vegetarien', 'quiche', 'pâte', array['automne', 'hiver']::text[], 4, 15, 40, 10, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte, la piquer et la précuire 10 min.","Faire fondre les poireaux émincés 12 min dans l’huile, à couvert, avec une pincée de sel : ils doivent être tendres et sans coloration.","Battre les œufs avec le lait, la crème de riz, la muscade, le sel et le poivre.","Étaler les poireaux sur la pâte, verser l’appareil.","Disposer les rondelles de chèvre et cuire 35 à 40 min.","Laisser tiédir 10 min. Servir avec une salade."]'::jsonb, 'Les poireaux doivent être bien égouttés. Bonne chaude ou froide.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('minestrone', 'recette', 'Minestrone', 'vegetarien', 'soupe', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, null, true, true, null, array[]::text[], '["Couper tous les légumes en petits dés de taille égale.","Faire revenir le poireau, le céleri, les carottes et l’ail 5 min dans l’huile.","Ajouter les tomates, le bouillon et 1,5 L d’eau. Cuire 15 min.","Ajouter les courgettes, les haricots blancs rincés et les pâtes. Cuire 12 min.","Goûter et saler.","Servir chaque bol avec une cuillère de pesto et du parmesan."]'::jsonb, 'Les pâtes gonflent en refroidissant : ajouter de l’eau au réchauffage. Se congèle sans les pâtes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'carotte', 200::numeric, null, null),
  (1, 'courgette', 300::numeric, null, null),
  (2, 'poireau', 1::numeric, null, null),
  (3, 'celeri', 2::numeric, null, null),
  (4, 'haricots-blancs', 1::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'pates', 250::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'bouillon', 2::numeric, null, null),
  (9, 'pesto', 60::numeric, null, null),
  (10, 'parmesan', 40::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'minestrone' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-de-lentilles-corail-carottes-et-cumin', 'recette', 'Soupe de lentilles corail, carottes et cumin', 'vegetarien', 'soupe', 'lentilles', array['automne', 'hiver']::text[], 4, 10, 25, null, true, true, null, array['mixeur']::text[], '["Faire revenir l’oignon et l’ail 4 min dans l’huile avec le cumin et le paprika.","Ajouter les carottes en rondelles, les lentilles rincées, le bouillon et 1,2 L d’eau.","Cuire 20 min : lentilles et carottes doivent être très tendres.","Mixer avec le lait de coco jusqu’à ce que ce soit lisse. Saler.","Ajouter le jus du citron.","Servir avec la coriandre et le pain grillé."]'::jsonb, 'Soupe-repas riche en protéines grâce aux lentilles. Se congèle.', true)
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
  (10, 'pain-campagne', 250::numeric, null, null),
  (11, 'huile-olive', 1::numeric, 'cs', null),
  (12, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('ratatouille-oeufs-et-semoule', 'recette', 'Ratatouille, œufs et semoule', 'vegetarien', 'mijote', 'semoule', array['ete']::text[], 4, 25, 45, null, true, true, null, array[]::text[], '["Couper courgettes et aubergines en dés de 2 cm, les tomates en quartiers et les oignons en lamelles.","Faire dorer les aubergines 8 min dans 2 cs d’huile, réserver. Faire de même avec les courgettes 5 min.","Faire fondre les oignons et l’ail 5 min dans 1 cs d’huile, ajouter les tomates et les herbes, cuire 10 min.","Remettre aubergines et courgettes, saler, poivrer et mijoter 20 min à couvert.","Creuser 4 puits, y casser les œufs, couvrir et cuire 6 min.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile."]'::jsonb, 'Cuire les légumes séparément garde leur goût. La ratatouille est encore meilleure le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('moussaka-vegetarienne-aux-lentilles', 'recette', 'Moussaka végétarienne aux lentilles', 'vegetarien', 'gratin', 'lentilles', array['ete']::text[], 4, 30, 50, 15, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Couper les aubergines en tranches, les badigeonner de 4 cs d’huile, saler et rôtir 20 min.","Faire revenir l’oignon et l’ail dans 1 cs d’huile, ajouter les lentilles rincées, les tomates, la cannelle et 40 cl d’eau. Cuire 25 min.","Béchamel : 1 cs d’huile, la farine, puis le lait en fouettant. Cuire 5 min, laisser tiédir, ajouter l’œuf battu, sel et poivre.","Baisser le four à 180 °C. Alterner aubergines et lentilles dans le plat.","Couvrir de béchamel et de feta émiettée. Cuire 35 min.","Laisser reposer 15 min avant de couper."]'::jsonb, 'Les lentilles remplacent la viande sans perdre en protéines. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-alla-norma-aubergines-tomate-mozzarella', 'recette', 'Pâtes alla Norma (aubergines, tomate, mozzarella)', 'vegetarien', 'pates', 'pâtes', array['ete']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Couper les aubergines en cubes de 2 cm. Les faire dorer 12 min dans 3 cs d’huile à feu moyen, en remuant. Saler.","Réserver la moitié des aubergines. Ajouter l’ail et le piment au reste, puis les tomates. Cuire 12 min.","Cuire les pâtes.","Mélanger pâtes, sauce et aubergines réservées.","Ajouter la mozzarella en morceaux et le basilic, mélanger hors du feu.","Servir avec le parmesan et un filet d’huile."]'::jsonb, 'Classique sicilien. Saler les aubergines après la cuisson, pas avant : elles absorbent moins d’huile.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gnocchis-gratines-tomate-mozzarella', 'recette', 'Gnocchis gratinés tomate-mozzarella', 'vegetarien', 'gratin', 'gnocchis', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 25, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C.","Faire revenir l’ail 1 min dans l’huile, ajouter le coulis et l’origan, saler et cuire 5 min.","Ajouter les épinards et les gnocchis crus, mélanger.","Verser dans un plat, couvrir de mozzarella en morceaux et de parmesan.","Cuire 20 min : les gnocchis cuisent dans la sauce et le fromage gratine."]'::jsonb, 'Recette en un plat, sans précuisson des gnocchis.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tortilla-de-patatas', 'recette', 'Tortilla de patatas', 'vegetarien', 'omelette', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Éplucher les pommes de terre, les couper en fines lamelles. Émincer les oignons.","Les cuire doucement 20 min dans 5 cs d’huile, à feu moyen-doux, à couvert : elles doivent confire sans dorer. Saler.","Battre les œufs avec le paprika, le sel et le poivre. Ajouter les pommes de terre égouttées et laisser reposer 5 min.","Chauffer le reste d’huile dans une poêle de 24 cm, verser le mélange et cuire 6 min à feu doux.","Retourner la tortilla à l’aide d’une assiette et cuire encore 4 min.","Cuire les haricots verts 8 min à l’eau salée. Servir la tortilla en parts, tiède ou froide."]'::jsonb, 'Garder l’huile de cuisson des pommes de terre pour une autre recette. La tortilla est parfaite en boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('frittata-de-courgettes-a-la-feta-et-boulgour', 'recette', 'Frittata de courgettes à la feta et boulgour', 'vegetarien', 'omelette', 'boulgour', array['ete']::text[], 4, 15, 25, null, true, true, 'moule à manqué (24 cm)', array['four']::text[], '["Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Couper les courgettes en fines rondelles, l’oignon rouge en lamelles. Les faire revenir 8 min dans 2 cs d’huile, dans une poêle allant au four.","Battre les œufs avec la menthe ciselée, sel et poivre. Verser sur les légumes, parsemer de feta.","Cuire 8 min à feu doux, couvert.","Finir 5 min sous le gril du four.","Servir avec le boulgour mélangé aux tomates en dés et au reste d’huile."]'::jsonb, 'Sans poêle allant au four, retourner la frittata sur une assiette pour cuire l’autre face.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('couscous-aux-legumes-et-pois-chiches', 'recette', 'Couscous aux légumes et pois chiches', 'vegetarien', 'couscous', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 45, null, true, true, null, array[]::text[], '["Faire revenir l’oignon émincé 4 min dans 2 cs d’huile, ajouter le concentré et les épices.","Ajouter les carottes et les navets en tronçons, 1,5 L d’eau et le sel. Cuire 20 min.","Ajouter la courge en cubes, les courgettes et les pois chiches, cuire 15 min.","Faire gonfler les raisins secs 5 min dans un peu de bouillon.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir la semoule avec les légumes, le bouillon et les raisins."]'::jsonb, 'Servir avec de la harissa à part. Le bouillon se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tajine-de-legumes-aux-abricots', 'recette', 'Tajine de légumes aux abricots', 'vegetarien', 'tajine', 'semoule', array['automne', 'hiver']::text[], 4, 20, 40, null, true, true, null, array[]::text[], '["Faire fondre les oignons émincés 6 min dans l’huile. Ajouter l’ail et les épices, remuer 1 min.","Ajouter les carottes en rondelles et la patate douce en cubes, mélanger.","Ajouter les abricots coupés en deux, le miel, les pois chiches et 40 cl d’eau. Saler.","Couvrir et cuire 25 min à feu doux : les légumes doivent être fondants.","Préparer la semoule.","Servir parsemé de coriandre."]'::jsonb, 'Ajouter des amandes grillées pour du croquant. Encore meilleur le lendemain.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-chou-fleur-et-pommes-de-terre', 'recette', 'Gratin de chou-fleur et pommes de terre', 'vegetarien', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 35, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire le chou-fleur en bouquets et les pommes de terre en rondelles 10 min à l’eau salée. Bien égoutter.","Béchamel : chauffer l’huile, ajouter la farine 1 min, puis le lait en fouettant. Cuire 5 min.","Hors du feu, ajouter les œufs battus, la moitié du comté, la muscade, sel et poivre.","Disposer les légumes dans le plat, napper de sauce.","Parsemer du reste de comté et gratiner 25 min."]'::jsonb, 'Les œufs dans la béchamel apportent des protéines et une sauce plus tenue.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-pesto-haricots-verts-et-pommes-de-terre', 'recette', 'Pâtes au pesto, haricots verts et pommes de terre', 'vegetarien', 'pates', 'pâtes', array['ete']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Couper les pommes de terre en petits dés et les haricots verts en tronçons.","Mettre les pommes de terre dans l’eau bouillante salée, ajouter les pâtes 2 min plus tard, puis les haricots verts 6 min avant la fin.","Garder un verre d’eau de cuisson et égoutter le tout.","Mélanger avec le pesto et un peu d’eau de cuisson pour une sauce onctueuse.","Ajouter les tomates cerises coupées en deux et le parmesan.","Arroser d’un filet d’huile."]'::jsonb, 'C’est la recette traditionnelle de Ligurie, d’où vient le pesto. Bonne aussi froide.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('falafels-au-four-et-semoule-aux-herbes', 'recette', 'Falafels au four et semoule aux herbes', 'vegetarien', 'boulettes', 'semoule', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, 20, true, true, 'plaque de four', array['four', 'mixeur']::text[], '["Mixer grossièrement les pois chiches bien égouttés et séchés avec l’oignon, l’ail, le persil, la coriandre, les épices, la farine et le sel : la pâte doit rester granuleuse.","Former 20 boulettes un peu aplaties et les mettre 20 min au frais.","Préchauffer le four à 200 °C. Les poser sur une plaque, les badigeonner de 3 cs d’huile.","Cuire 25 min en les retournant à mi-cuisson.","Préparer la semoule avec le même volume d’eau bouillante salée, ajouter le jus du citron, le reste d’huile et les herbes restantes.","Servir avec les tomates en dés."]'::jsonb, 'Bien sécher les pois chiches pour des falafels qui se tiennent. Ils se congèlent crus.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('wok-de-tofu-brocoli-et-nouilles', 'recette', 'Wok de tofu, brocoli et nouilles', 'vegetarien', 'wok', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Presser le tofu 10 min entre deux torchons, puis le couper en cubes.","Cuire les nouilles, les rincer à l’eau froide.","Sauce : sauce soja, miel, Maïzena et 5 cs d’eau.","Dorer le tofu 8 min dans 2 cs d’huile, réserver.","Faire sauter l’ail, le gingembre, la carotte et le brocoli 5 min dans le reste d’huile.","Ajouter les nouilles, le tofu et la sauce, mélanger 2 min. Servir avec les cacahuètes et l’huile de sésame."]'::jsonb, 'Presser le tofu le rend plus ferme et plus savoureux.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('riz-saute-au-tofu-et-legumes', 'recette', 'Riz sauté au tofu et légumes', 'vegetarien', 'riz-saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire le riz la veille ou l’étaler pour le refroidir.","Couper le tofu pressé en dés, le dorer 8 min dans 2 cs d’huile avec le cinq-épices et 1 cs de sauce soja. Réserver.","Brouiller les œufs dans la poêle, réserver.","Faire sauter l’oignon et la carotte en dés 4 min dans le reste d’huile, ajouter les petits pois 2 min.","Ajouter le riz et le faire sauter 5 min à feu vif.","Ajouter le tofu, les œufs et le reste de sauce soja."]'::jsonb, 'Un riz froid de la veille saute sans coller.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('parmentier-vegetarien-aux-lentilles', 'recette', 'Parmentier végétarien aux lentilles', 'vegetarien', 'gratin', 'pommes de terre', array['automne', 'hiver']::text[], 4, 25, 30, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Cuire les pommes de terre 20 min à l’eau salée.","Faire revenir l’oignon, l’ail, la carotte râpée et les champignons hachés 8 min dans 2 cs d’huile.","Ajouter les lentilles rincées, le concentré, le thym et 60 cl d’eau. Cuire 25 min, saler.","Préchauffer le four à 200 °C. Écraser les pommes de terre avec le lait chaud et le reste d’huile.","Étaler les lentilles dans le plat, couvrir de purée et d’emmental.","Gratiner 25 min."]'::jsonb, 'Les champignons hachés donnent du goût « viande ». Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-aux-champignons-et-creme-de-riz', 'recette', 'Pâtes aux champignons et crème de riz', 'vegetarien', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Cuire les tagliatelles.","Faire dorer les champignons émincés 8 min à feu vif dans l’huile, sans couvrir, en une seule couche si possible.","Ajouter les échalotes et l’ail 2 min.","Ajouter la crème de riz, saler et poivrer, cuire 3 min.","Mélanger avec les pâtes et un peu d’eau de cuisson.","Servir avec le parmesan et le persil."]'::jsonb, 'Ajouter des petits pois ou un œuf mollet pour plus de protéines.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('polenta-cremeuse-et-poelee-de-champignons', 'recette', 'Polenta crémeuse et poêlée de champignons', 'vegetarien', 'poelee', 'polenta', array['automne']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Faire dorer les champignons en quartiers 8 min à feu vif dans 2 cs d’huile, ajouter l’ail, le thym et le persil. Saler.","Cuire les œufs mollets 6 min 30, les refroidir et les écaler.","Polenta : porter le lait et 50 cl d’eau salée à ébullition, verser la polenta en pluie en fouettant, cuire 5 min.","Ajouter le parmesan et le reste d’huile à la polenta.","Servir la polenta avec les champignons et un œuf mollet."]'::jsonb, 'La polenta se fige en refroidissant : le lendemain, la poêler en tranches.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour', 'recette', 'Chou-fleur rôti au curcuma, pois chiches et boulgour', 'vegetarien', 'roti-four', 'boulgour', array['automne', 'hiver']::text[], 4, 15, 35, null, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 210 °C.","Couper le chou-fleur en bouquets et l’oignon rouge en quartiers. Les mélanger avec les pois chiches, 3 cs d’huile, les épices et le sel.","Rôtir 30 min en remuant à mi-cuisson : le chou-fleur doit être doré sur les bords.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Mélanger le boulgour avec le jus du citron, le persil et le reste d’huile.","Servir les légumes sur le boulgour avec la feta émiettée."]'::jsonb, 'Rôti, le chou-fleur devient sucré et noisette. Bon froid en salade.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lentilles-mijotees-aux-carottes', 'recette', 'Lentilles mijotées aux carottes', 'vegetarien', 'mijote', 'lentilles', array['hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, le céleri, les carottes en rondelles et l’ail 5 min dans l’huile.","Ajouter les lentilles rincées, les tomates, le laurier, le thym, le bouillon et 1 L d’eau.","Cuire 30 min à feu doux.","Cuire les œufs mollets 6 min 30.","Saler et poivrer les lentilles, ajouter la moutarde.","Servir avec l’œuf coupé en deux."]'::jsonb, 'Plat réconfortant et très économique. Se congèle.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lasagnes-epinards-et-chevre', 'recette', 'Lasagnes épinards et chèvre', 'vegetarien', 'lasagnes', 'pâtes', array['hiver']::text[], 4, 25, 40, 10, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire décongeler les épinards avec l’ail 8 min, les presser fortement.","Béchamel : 4 cs d’huile, la farine 1 min, puis le lait en fouettant. Cuire 5 min avec la muscade, sel et poivre.","Mélanger la moitié de la béchamel avec les épinards.","Préchauffer le four à 180 °C. Huiler le plat, alterner lasagnes, épinards et rondelles de chèvre sur 3 couches.","Couvrir du reste de béchamel et d’emmental.","Cuire 40 min, laisser reposer 10 min."]'::jsonb, 'Bien presser les épinards : c’est le secret de lasagnes qui se tiennent.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tarte-a-la-tomate-moutarde-et-lentilles', 'recette', 'Tarte à la tomate, moutarde et lentilles', 'vegetarien', 'quiche', 'pâte', array['ete']::text[], 4, 15, 35, null, true, true, 'moule à tarte (28 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Foncer le moule avec la pâte et la piquer.","Étaler la moutarde au fond et parsemer de comté.","Couper les tomates en rondelles, les disposer en rosace, saler, poivrer, parsemer d’herbes et arroser d’1 cs d’huile.","Cuire 35 min.","Cuire les lentilles 25 min, les assaisonner avec l’échalote, le vinaigre et le reste d’huile.","Servir la tarte tiède avec la salade de lentilles."]'::jsonb, 'Laisser dégorger les tomates 10 min sur du papier absorbant pour une pâte croustillante.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('butternut-rotie-boulgour-et-feta', 'recette', 'Butternut rôtie, boulgour et feta', 'vegetarien', 'roti-four', 'boulgour', array['automne', 'hiver']::text[], 4, 15, 35, null, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 210 °C. Couper la courge en cubes et l’oignon rouge en quartiers.","Mélanger avec 3 cs d’huile, le miel, le paprika, le cumin et le sel. Rôtir 30 min.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Mélanger le boulgour avec les épinards crus et le reste d’huile.","Ajouter la courge rôtie et la feta émiettée, poivrer."]'::jsonb, 'Ajouter des pois chiches à rôtir avec la courge pour plus de protéines.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('cassoulet-vegetarien', 'recette', 'Cassoulet végétarien', 'vegetarien', 'mijote', 'haricots', array['hiver']::text[], 4, 15, 40, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 180 °C.","Faire revenir l’oignon, le poireau, les carottes en rondelles et l’ail 6 min dans 2 cs d’huile.","Ajouter les champignons en quartiers 5 min.","Ajouter les tomates, le thym, le laurier, le bouillon, 30 cl d’eau et les haricots égouttés. Cuire 10 min.","Verser dans un plat, parsemer de chapelure et arroser du reste d’huile.","Cuire 30 min au four, jusqu’à ce que la croûte soit dorée. Servir avec le pain."]'::jsonb, 'Ajouter des saucisses végétales ou du tofu fumé pour plus de protéines. Se congèle.', true)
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
  (11, 'pain-campagne', 250::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null),
  (14, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'cassoulet-vegetarien' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bol-de-boulgour-pois-chiches-rotis-et-legumes', 'recette', 'Bol de boulgour, pois chiches rôtis et légumes', 'vegetarien', 'bol', 'boulgour', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, null, true, true, 'plaque de four', array['four']::text[], '["Préchauffer le four à 210 °C. Couper la patate douce en cubes.","Mélanger la patate douce et les pois chiches séchés avec 2 cs d’huile, le paprika, le cumin et le sel. Rôtir 30 min.","Cuire le boulgour 12 min.","Vinaigrette : jus du citron, sauce soja, reste d’huile.","Râper la carotte.","Composer les bols : boulgour, épinards, carotte, légumes rôtis, vinaigrette."]'::jsonb, 'Bon tiède ou froid, idéal en boîte à lunch.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-patates-douces-et-epinards', 'recette', 'Gratin de patates douces et épinards', 'vegetarien', 'gratin', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 45, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Éplucher les patates douces et les couper en fines rondelles.","Faire décongeler les épinards avec l’ail, les presser.","Battre la crème de riz avec les œufs, la muscade, sel et poivre.","Huiler le plat, alterner patates douces, épinards et chèvre émietté.","Verser l’appareil et cuire 50 min, jusqu’à ce qu’une lame s’enfonce facilement."]'::jsonb, 'Couper les rondelles fines et régulières pour une cuisson homogène.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quiche-sans-pate-au-brocoli', 'recette', 'Quiche sans pâte au brocoli', 'vegetarien', 'quiche', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, 10, true, true, 'moule à manqué (26 cm)', array['four']::text[], '["Préchauffer le four à 180 °C. Cuire le brocoli en petits bouquets et les pommes de terre en dés 8 min à l’eau salée.","Faire revenir l’oignon émincé 4 min dans l’huile.","Fouetter les œufs avec la farine, puis le lait, la muscade, le sel, le poivre et la moitié de l’emmental.","Répartir les légumes dans un moule huilé, verser l’appareil.","Parsemer du reste d’emmental et cuire 40 min.","Laisser tiédir 10 min avant de couper."]'::jsonb, 'Plus légère qu’une quiche classique. Se mange chaude ou froide.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-de-legumes-d-hiver-au-lait-de-coco', 'recette', 'Curry de légumes d’hiver au lait de coco', 'vegetarien', 'curry', 'riz', array['hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans l’huile, ajouter le curry et le curcuma.","Ajouter la patate douce en cubes, les lentilles rincées, le lait de coco et 40 cl d’eau. Saler.","Cuire 10 min, puis ajouter le chou-fleur en petits bouquets et cuire encore 15 min.","Cuire le riz.","Goûter et servir avec la coriandre."]'::jsonb, 'Les lentilles corail fondent et épaississent la sauce tout en apportant des protéines.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('ragout-de-pois-chiches-et-epinards-au-paprika-fume', 'recette', 'Ragoût de pois chiches et épinards au paprika fumé', 'vegetarien', 'mijote', 'riz', array['automne', 'hiver']::text[], 4, 10, 25, null, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail 4 min dans l’huile, ajouter le paprika et le cumin 30 s.","Ajouter les pommes de terre en petits cubes, les tomates et 30 cl d’eau. Saler et cuire 15 min.","Ajouter les pois chiches et les épinards, cuire 8 min.","Creuser 4 puits, y casser les œufs, couvrir et cuire 6 min.","Cuire le riz et servir."]'::jsonb, 'Inspiré des « espinacas con garbanzos » andalouses. Se réchauffe très bien.', true)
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

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('buddha-bowl-patate-douce-pois-chiches-et-sauce-tahini', 'recette', 'Buddha bowl patate douce, pois chiches et sauce tahini', 'vegetarien', 'bol', 'patate douce', array['automne', 'hiver']::text[], 4, 20, 30, null, true, false, null, array['four']::text[], '["Préchauffer le four à 210 °C. Couper les patates douces en cubes de 2 cm.","Mélanger les patates douces et les pois chiches égouttés et bien séchés avec l’huile, le cumin, le paprika fumé et le sel. Rôtir 30 min sur une plaque en remuant à mi-cuisson : les pois chiches deviennent croustillants.","Sauce : mélanger le tahini, le jus d’1 citron, l’ail râpé, une pincée de sel, puis 6 cs d’eau petit à petit jusqu’à ce que ce soit lisse.","Émincer finement le chou rouge, râper la carotte, les arroser du jus du 2e citron.","Composer les bols : pousses d’épinards, patates douces, pois chiches, crudités, avocat en lamelles.","Napper de sauce tahini et parsemer de graines de courge grillées."]'::jsonb, 'Se mange tiède ou froid. Pour la boîte à lunch, couper l’avocat le jour même et garder la sauce à part.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'patate-douce', 700::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'chou-rouge', 0.25::numeric, null, null),
  (3, 'epinards-frais', 100::numeric, null, null),
  (4, 'avocat', 2::numeric, null, null),
  (5, 'carotte', 200::numeric, null, null),
  (6, 'tahini', 60::numeric, null, null),
  (7, 'citron', 2::numeric, null, null),
  (8, 'ail', 1::numeric, null, null),
  (9, 'cumin', 1::numeric, 'cc', null),
  (10, 'paprika-fume', 1::numeric, 'cc', null),
  (11, 'graines-courge', 30::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'buddha-bowl-patate-douce-pois-chiches-et-sauce-tahini' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chakchouka-aux-pois-chiches-et-feta', 'recette', 'Chakchouka aux pois chiches et feta', 'vegetarien', 'omelette', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Faire fondre les oignons émincés 8 min dans l’huile dans une grande poêle. Ajouter l’ail, le cumin, le paprika et la harissa, remuer 1 min.","Ajouter les tomates et les pois chiches égouttés, saler et laisser mijoter 15 min : la sauce doit épaissir.","Creuser 8 petits puits avec le dos d’une cuillère et y casser les œufs.","Couvrir et cuire 6 à 8 min à feu doux : les blancs doivent être pris et les jaunes encore coulants.","Parsemer de feta émiettée et de coriandre.","Servir directement dans la poêle avec le pain grillé."]'::jsonb, 'Version sans poivron du plat maghrébin. Pour le lendemain, cuire les œufs un peu plus (10 min) et réchauffer doucement.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'tomates-concassees', 2::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'pois-chiches', 1::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'paprika', 2::numeric, 'cc', null),
  (7, 'harissa', 1::numeric, 'cc', null),
  (8, 'feta', 100::numeric, null, null),
  (9, 'coriandre', 0.5::numeric, null, null),
  (10, 'pain-campagne', 300::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chakchouka-aux-pois-chiches-et-feta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('halloumi-grille-taboule-aux-herbes-et-houmous', 'recette', 'Halloumi grillé, taboulé aux herbes et houmous', 'vegetarien', 'grillade', 'boulgour', array['printemps', 'ete']::text[], 4, 25, 15, null, true, true, null, array['mixeur']::text[], '["Cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, l’étaler pour qu’il refroidisse.","Taboulé : hacher finement le persil et la menthe, couper tomates et concombre en petits dés, émincer l’oignon nouveau. Mélanger avec le boulgour, le jus de 2 citrons, 3 cs d’huile et ½ cc de sel.","Houmous : mixer les pois chiches égouttés avec le tahini, l’ail, le jus du 3e citron, le cumin, 2 cs d’huile, une pincée de sel et 4 à 6 cs d’eau froide jusqu’à ce qu’il soit très lisse.","Couper le halloumi en tranches de 1 cm, les éponger.","Les griller 2 min de chaque côté dans une poêle à peine huilée, jusqu’à ce qu’elles soient bien dorées.","Servir le halloumi chaud sur le taboulé, avec le houmous."]'::jsonb, 'Le halloumi est un fromage qui ne fond pas : il se grille. Le taboulé libanais contient beaucoup plus d’herbes que de boulgour.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'halloumi', 225::numeric, null, null),
  (1, 'boulgour', 200::numeric, null, null),
  (2, 'persil', 2::numeric, null, null),
  (3, 'menthe', 1::numeric, null, null),
  (4, 'tomate', 400::numeric, null, null),
  (5, 'concombre', 1::numeric, null, null),
  (6, 'oignon-nouveau', 2::numeric, null, null),
  (7, 'citron', 3::numeric, null, null),
  (8, 'pois-chiches', 1::numeric, null, null),
  (9, 'tahini', 40::numeric, null, null),
  (10, 'ail', 1::numeric, null, null),
  (11, 'cumin', 0.5::numeric, 'cc', null),
  (12, 'huile-olive', 6::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'halloumi-grille-taboule-aux-herbes-et-houmous' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-vert-de-tofu-et-legumes', 'recette', 'Curry vert de tofu et légumes', 'vegetarien', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Égoutter le tofu, le presser 10 min entre deux torchons sous un poids, puis le couper en cubes et le rouler dans la Maïzena.","Le faire dorer 8 min dans 2 cs d’huile en le retournant. Réserver.","Cuire le riz.","Faire revenir la pâte de curry 1 min dans le reste d’huile, ajouter un tiers du lait de coco et cuire 2 min.","Ajouter le reste du lait de coco, 10 cl d’eau, la sauce soja, la cassonade et les carottes en rondelles. Cuire 5 min, puis ajouter le brocoli et la courgette 5 min.","Ajouter le tofu, le jus du citron vert et le basilic."]'::jsonb, 'Presser le tofu est l’étape clé : il dore mieux et absorbe la sauce. La sauce poisson n’est pas végétarienne, d’où la sauce soja.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tofu', 400::numeric, null, null),
  (1, 'pate-curry-vert', 2::numeric, 'cs', null),
  (2, 'lait-coco', 400::numeric, null, null),
  (3, 'brocoli', 300::numeric, null, null),
  (4, 'courgette', 300::numeric, null, null),
  (5, 'carotte', 150::numeric, null, null),
  (6, 'sauce-soja', 2::numeric, 'cs', null),
  (7, 'cassonade', 1::numeric, 'cc', null),
  (8, 'citron-vert', 1::numeric, null, null),
  (9, 'basilic', 0.5::numeric, null, null),
  (10, 'riz', 300::numeric, null, null),
  (11, 'maizena', 1::numeric, 'cs', null),
  (12, 'huile-neutre', 3::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-vert-de-tofu-et-legumes' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tofu-croustillant-sauce-aigre-douce-riz', 'recette', 'Tofu croustillant sauce aigre-douce, riz', 'vegetarien', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array[]::text[], '["Presser le tofu 10 min, le couper en cubes et l’enrober de 2 cs de Maïzena.","Sauce : vinaigre, concentré, cassonade, sauce soja, 1 cs de Maïzena et 12 cl d’eau.","Cuire le riz.","Dorer le tofu 8 à 10 min dans 3 cs d’huile, jusqu’à ce qu’il soit croustillant. Réserver sur du papier absorbant.","Faire sauter l’oignon en pétales, la carotte en rondelles, l’ail et le gingembre 3 min, puis le brocoli et l’ananas 3 min.","Verser la sauce, cuire 1 min jusqu’à ce qu’elle épaississe, ajouter le tofu et mélanger. Parsemer de sésame."]'::jsonb, 'Ajouter le tofu à la toute fin pour qu’il reste croustillant.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tofu', 400::numeric, null, null),
  (1, 'maizena', 3::numeric, 'cs', null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'brocoli', 300::numeric, null, null),
  (5, 'ananas', 0.25::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 15::numeric, null, null),
  (8, 'vinaigre-riz', 3::numeric, 'cs', null),
  (9, 'concentre-tomate', 2::numeric, 'cs', null),
  (10, 'cassonade', 2::numeric, 'cs', null),
  (11, 'sauce-soja', 3::numeric, 'cs', null),
  (12, 'riz', 300::numeric, null, null),
  (13, 'huile-neutre', 4::numeric, 'cs', null),
  (14, 'graines-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tofu-croustillant-sauce-aigre-douce-riz' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('mapo-tofu-aux-champignons', 'recette', 'Mapo tofu aux champignons', 'vegetarien', 'saute', 'riz', array['automne', 'hiver']::text[], 4, 15, 20, null, true, true, null, array['mixeur']::text[], '["Couper le tofu en cubes de 2 cm et les plonger 2 min dans l’eau frémissante salée : il se tiendra mieux.","Hacher finement les champignons (au couteau ou au mixeur) : ils remplacent la viande hachée.","Les faire revenir 8 min à feu vif dans l’huile neutre jusqu’à ce qu’ils soient bien dorés. Ajouter l’ail, le gingembre, le blanc des oignons, le piment et le poivre 1 min.","Ajouter le miso, la sauce soja et 25 cl d’eau avec le bouillon. Porter à ébullition.","Ajouter le tofu délicatement, cuire 5 min, puis lier avec la Maïzena délayée. Finir avec l’huile de sésame et le vert des oignons.","Servir avec le riz et le brocoli cuit 5 min à la vapeur."]'::jsonb, 'Plat du Sichuan, normalement très épicé : ajuster le piment.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tofu', 500::numeric, null, null),
  (1, 'champignon', 300::numeric, null, null),
  (2, 'oignon-nouveau', 3::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 20::numeric, null, null),
  (5, 'miso', 1::numeric, 'cs', null),
  (6, 'sauce-soja', 3::numeric, 'cs', null),
  (7, 'piment', 1::numeric, 'cc', null),
  (8, 'poivre', 0.5::numeric, 'cc', null),
  (9, 'maizena', 1::numeric, 'cs', null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'brocoli', 300::numeric, null, null),
  (12, 'riz', 280::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'huile-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'mapo-tofu-aux-champignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tempeh-laque-au-miso-riz-complet-et-brocoli', 'recette', 'Tempeh laqué au miso, riz complet et brocoli', 'vegetarien', 'saute', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Cuire le riz complet 30 min dans 2,5 fois son volume d’eau salée.","Couper le tempeh en tranches et le cuire 10 min à la vapeur (ou à l’eau frémissante) : il perd son amertume.","Laque : mélanger le miso, le sirop d’érable, la sauce soja, le vinaigre, le gingembre râpé et 2 cs d’eau.","Dorer le tempeh 3 min de chaque côté dans l’huile, verser la laque et cuire 2 min en retournant pour bien l’enrober.","Cuire le brocoli et la carotte en rondelles 6 min à la vapeur.","Servir avec le riz, le sésame et l’oignon nouveau."]'::jsonb, 'Le tempeh (soja fermenté) est très riche en protéines et en fibres.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tempeh', 400::numeric, null, null),
  (1, 'miso', 2::numeric, 'cs', null),
  (2, 'sirop-erable', 2::numeric, 'cs', null),
  (3, 'sauce-soja', 2::numeric, 'cs', null),
  (4, 'vinaigre-riz', 1::numeric, 'cs', null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'brocoli', 500::numeric, null, null),
  (7, 'carotte', 200::numeric, null, null),
  (8, 'riz-complet', 280::numeric, null, null),
  (9, 'graines-sesame', 1::numeric, 'cs', null),
  (10, 'oignon-nouveau', 2::numeric, null, null),
  (11, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tempeh-laque-au-miso-riz-complet-et-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-soba-tofu-edamame-et-sauce-sesame', 'recette', 'Salade de soba, tofu, edamame et sauce sésame', 'vegetarien', 'salade', 'nouilles', array['printemps', 'ete']::text[], 4, 20, 10, null, true, false, null, array[]::text[], '["Cuire les soba selon le paquet (environ 5 min), les rincer longuement à l’eau froide pour retirer l’amidon.","Cuire les edamame 4 min, les rafraîchir.","Sauce : tahini, sauce soja, vinaigre de riz, miel, gingembre râpé, huile de sésame et 3 cs d’eau.","Couper le tofu fumé en dés, la carotte et le concombre en julienne, émincer finement le chou.","Mélanger les nouilles, les légumes, le tofu, les edamame et la sauce.","Parsemer de sésame et d’oignon nouveau."]'::jsonb, 'Les soba (nouilles de sarrasin) se mangent souvent froides au Japon. Salade de boîte à lunch idéale.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'soba', 250::numeric, null, null),
  (1, 'tofu-fume', 200::numeric, null, null),
  (2, 'edamame', 250::numeric, null, null),
  (3, 'carotte', 200::numeric, null, null),
  (4, 'concombre', 1::numeric, null, null),
  (5, 'chou-rouge', 0.25::numeric, null, null),
  (6, 'oignon-nouveau', 2::numeric, null, null),
  (7, 'tahini', 3::numeric, 'cs', null),
  (8, 'sauce-soja', 3::numeric, 'cs', null),
  (9, 'vinaigre-riz', 2::numeric, 'cs', null),
  (10, 'miel', 1::numeric, 'cs', null),
  (11, 'gingembre', 10::numeric, null, null),
  (12, 'graines-sesame', 2::numeric, 'cs', null),
  (13, 'huile-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-soba-tofu-edamame-et-sauce-sesame' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-d-udon-au-miso-champignons-et-pak-choi', 'recette', 'Soupe d’udon au miso, champignons et pak choï', 'vegetarien', 'soupe', 'nouilles', array['automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire les œufs 6 min 30, les refroidir et les écaler.","Faire revenir l’ail et le gingembre râpés 1 min dans l’huile de sésame, ajouter les champignons émincés 3 min.","Ajouter 1,6 L d’eau et le bouillon, porter à frémissement 5 min.","Ajouter le tofu en cubes, le pak choï coupé en quatre et les udon, cuire 3 min.","Hors du feu, délayer le miso dans une louche de bouillon et le reverser avec la sauce soja.","Servir avec l’œuf coupé en deux et l’oignon nouveau."]'::jsonb, 'Ne jamais faire bouillir le miso. Pour le lendemain, garder nouilles et bouillon séparés.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'udon', 600::numeric, null, null),
  (1, 'miso', 4::numeric, 'cs', null),
  (2, 'tofu', 300::numeric, null, null),
  (3, 'champignon', 300::numeric, null, null),
  (4, 'pak-choi', 3::numeric, null, null),
  (5, 'oeuf', 4::numeric, null, null),
  (6, 'gingembre', 20::numeric, null, null),
  (7, 'ail', 2::numeric, null, null),
  (8, 'sauce-soja', 3::numeric, 'cs', null),
  (9, 'oignon-nouveau', 3::numeric, null, null),
  (10, 'bouillon', 1::numeric, null, null),
  (11, 'huile-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-d-udon-au-miso-champignons-et-pak-choi' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bibimbap-vegetarien', 'recette', 'Bibimbap végétarien', 'vegetarien', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 30, 20, null, true, true, null, array[]::text[], '["Cuire le riz rond.","Sauce pimentée : concentré de tomate, miel, piment, 1 cs de sauce soja, 1 cs d’huile de sésame et 1 cs d’eau.","Faire sauter séparément, chacun 2 à 3 min avec un peu d’huile neutre, d’ail et de sauce soja : les carottes en julienne, la courgette en bâtonnets, les champignons émincés, les épinards, puis les pousses de soja.","Dorer le tofu en dés 6 min avec 1 cs de sauce soja.","Cuire les œufs au plat, jaune coulant.","Dans chaque bol : riz, légumes en petits tas tout autour, tofu, œuf au centre, sésame et sauce. On mélange tout à table."]'::jsonb, 'Le gochujang coréen est remplacé ici par une sauce tomate-miel-piment. Pour le lendemain, cuire l’œuf plus longtemps.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz-rond', 300::numeric, null, null),
  (1, 'oeuf', 4::numeric, null, null),
  (2, 'epinards-frais', 200::numeric, null, null),
  (3, 'carotte', 250::numeric, null, null),
  (4, 'champignon', 250::numeric, null, null),
  (5, 'courgette', 250::numeric, null, null),
  (6, 'germes-soja', 150::numeric, null, null),
  (7, 'tofu', 200::numeric, null, null),
  (8, 'sauce-soja', 4::numeric, 'cs', null),
  (9, 'ail', 2::numeric, null, null),
  (10, 'huile-sesame', 2::numeric, 'cs', null),
  (11, 'graines-sesame', 2::numeric, 'cs', null),
  (12, 'concentre-tomate', 1::numeric, 'cs', null),
  (13, 'miel', 1::numeric, 'cs', null),
  (14, 'piment', 1::numeric, 'cc', null),
  (15, 'huile-neutre', 3::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bibimbap-vegetarien' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('dahl-de-pois-casses-au-lait-de-coco', 'recette', 'Dahl de pois cassés au lait de coco', 'vegetarien', 'dahl', 'riz', array['automne', 'hiver']::text[], 4, 10, 45, null, true, true, null, array[]::text[], '["Rincer les pois cassés. Les cuire 30 min dans 1 L d’eau, en écumant au début.","Faire revenir l’oignon, l’ail et le gingembre 5 min dans l’huile, ajouter les épices 1 min.","Ajouter ce mélange aux pois cassés avec les tomates, le lait de coco et le sel. Cuire encore 15 min en remuant souvent.","Ajouter les épinards et cuire 5 min.","Cuire le riz.","Finir le dahl avec le jus du citron et la coriandre."]'::jsonb, 'Les pois cassés remplacent les lentilles : dahl plus épais, très riche en fibres. Se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pois-casses', 300::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 20::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'curcuma', 1::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'garam-masala', 1::numeric, 'cc', null),
  (9, 'epinards-surgeles', 300::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'riz', 220::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'dahl-de-pois-casses-au-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('aloo-gobi-aux-pois-chiches-curry-de-chou-fleur-et-pommes-de-terre', 'recette', 'Aloo gobi aux pois chiches (curry de chou-fleur et pommes de terre)', 'vegetarien', 'curry', 'pommes de terre', array['automne', 'hiver']::text[], 4, 20, 30, null, true, true, null, array[]::text[], '["Couper le chou-fleur en petits bouquets et les pommes de terre en cubes de 2 cm.","Les faire dorer 10 min dans 3 cs d’huile dans une grande sauteuse, avec le curcuma et ½ cc de sel.","Pousser les légumes sur le côté, ajouter le reste d’huile, l’oignon haché, l’ail, le gingembre, le cumin et la coriandre moulue, cuire 3 min.","Ajouter les tomates en dés et 10 cl d’eau, couvrir et cuire 15 min.","Ajouter les pois chiches, les petits pois et le garam masala, cuire 5 min à découvert.","Servir avec la coriandre et les pains pita chauds."]'::jsonb, 'Curry sec du nord de l’Inde. Se réchauffe très bien.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'chou-fleur', 1::numeric, null, null),
  (1, 'pomme-de-terre', 500::numeric, null, null),
  (2, 'pois-chiches', 2::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'tomate', 300::numeric, null, null),
  (5, 'ail', 3::numeric, null, null),
  (6, 'gingembre', 20::numeric, null, null),
  (7, 'curcuma', 1::numeric, 'cc', null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'garam-masala', 2::numeric, 'cc', null),
  (10, 'coriandre-moulue', 1::numeric, 'cc', null),
  (11, 'petits-pois', 200::numeric, null, null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'pain-pita', 4::numeric, null, null),
  (14, 'huile-neutre', 4::numeric, 'cs', null),
  (15, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'aloo-gobi-aux-pois-chiches-curry-de-chou-fleur-et-pommes-de-terre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('epinards-epices-au-halloumi-riz-basmati', 'recette', 'Épinards épicés au halloumi, riz basmati', 'vegetarien', 'curry', 'riz', array['automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array['mixeur']::text[], '["Faire décongeler les épinards dans une casserole 8 min, puis les mixer grossièrement.","Couper le halloumi en cubes et les faire dorer 4 min à sec dans une poêle. Réserver.","Faire revenir l’oignon, l’ail et le gingembre 5 min dans l’huile, ajouter les épices 1 min.","Ajouter les tomates, cuire 5 min, puis les épinards, les pois chiches et la crème de riz. Cuire 8 min.","Cuire le riz.","Ajouter le halloumi au dernier moment et servir."]'::jsonb, 'Inspiré du saag paneer : le halloumi remplace le paneer, introuvable en supermarché.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'halloumi', 225::numeric, null, null),
  (1, 'epinards-surgeles', 750::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 3::numeric, null, null),
  (4, 'gingembre', 20::numeric, null, null),
  (5, 'tomates-concassees', 1::numeric, null, null),
  (6, 'garam-masala', 2::numeric, 'cc', null),
  (7, 'cumin', 1::numeric, 'cc', null),
  (8, 'curcuma', 0.5::numeric, 'cc', null),
  (9, 'creme-riz', 100::numeric, null, null),
  (10, 'pois-chiches', 1::numeric, null, null),
  (11, 'riz', 280::numeric, null, null),
  (12, 'huile-neutre', 2::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'epinards-epices-au-halloumi-riz-basmati' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('chili-de-haricots-noirs-et-patate-douce', 'recette', 'Chili de haricots noirs et patate douce', 'vegetarien', 'chili', 'patate douce', array['automne', 'hiver']::text[], 4, 15, 35, null, true, true, null, array[]::text[], '["Faire revenir les oignons et l’ail 5 min dans l’huile, ajouter les épices et le cacao 1 min.","Ajouter la patate douce en cubes de 2 cm, les tomates et 30 cl d’eau. Saler, couvrir et cuire 20 min.","Ajouter les haricots noirs rincés et le maïs, cuire 10 min à découvert en écrasant quelques haricots pour épaissir.","Couper l’avocat en dés, l’arroser de citron vert.","Servir avec une cuillère de yaourt au soja, l’avocat et la coriandre."]'::jsonb, 'Le cacao (sans sucre) donne de la profondeur au chili, sans goût de chocolat. Se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-noirs', 2::numeric, null, null),
  (1, 'patate-douce', 600::numeric, null, null),
  (2, 'tomates-concassees', 2::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 3::numeric, null, null),
  (5, 'mais', 1::numeric, null, null),
  (6, 'cumin', 2::numeric, 'cc', null),
  (7, 'paprika-fume', 2::numeric, 'cc', null),
  (8, 'cannelle', 0.5::numeric, 'cc', null),
  (9, 'origan', 1::numeric, 'cc', null),
  (10, 'cacao', 1::numeric, 'cs', null),
  (11, 'avocat', 1::numeric, null, null),
  (12, 'soja-nature', 150::numeric, null, null),
  (13, 'citron-vert', 1::numeric, null, null),
  (14, 'coriandre', 0.5::numeric, null, null),
  (15, 'huile-olive', 2::numeric, 'cs', null),
  (16, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'chili-de-haricots-noirs-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('burritos-vegetariens-riz-haricots-noirs-et-mais', 'recette', 'Burritos végétariens riz, haricots noirs et maïs', 'vegetarien', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 25, null, true, true, null, array[]::text[], '["Cuire le riz, le mélanger avec le jus d’1 citron vert et la moitié de la coriandre.","Faire revenir l’oignon et l’ail 4 min dans l’huile, ajouter les épices, les haricots noirs rincés et 10 cl d’eau. Cuire 8 min en écrasant la moitié des haricots. Saler.","Salsa : tomates en dés, maïs, reste de coriandre, jus du 2e citron vert, sel.","Réchauffer les tortillas. Garnir chacune de riz, haricots, salsa, cheddar râpé, salade et avocat.","Rouler en repliant les côtés, puis dorer 1 min de chaque côté dans une poêle sèche."]'::jsonb, 'Les burritos se congèlent bien, enveloppés un par un (sans salade ni avocat). Réchauffer au four.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tortilla', 8::numeric, null, null),
  (1, 'riz', 150::numeric, null, null),
  (2, 'haricots-noirs', 2::numeric, null, null),
  (3, 'mais', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'cumin', 1::numeric, 'cc', null),
  (7, 'paprika-fume', 1::numeric, 'cc', null),
  (8, 'tomate', 300::numeric, null, null),
  (9, 'citron-vert', 2::numeric, null, null),
  (10, 'coriandre', 1::numeric, null, null),
  (11, 'cheddar', 100::numeric, null, null),
  (12, 'salade', 0.5::numeric, null, null),
  (13, 'avocat', 1::numeric, null, null),
  (14, 'huile-olive', 2::numeric, 'cs', null),
  (15, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'burritos-vegetariens-riz-haricots-noirs-et-mais' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('quesadillas-aux-haricots-rouges-et-cheddar-salade-de-chou', 'recette', 'Quesadillas aux haricots rouges et cheddar, salade de chou', 'vegetarien', 'wrap', 'tortillas', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array[]::text[], '["Écraser grossièrement les haricots rouges avec les épices, le jus d’½ citron vert et une pincée de sel.","Salade : émincer le chou rouge, râper la carotte, assaisonner avec le reste de jus de citron vert, 1 cs d’huile et du sel.","Étaler la purée de haricots sur une moitié de chaque tortilla, ajouter l’oignon rouge émincé, le maïs, la coriandre et le cheddar râpé. Replier.","Cuire 2 à 3 min de chaque côté dans une poêle à peine huilée, jusqu’à ce que le fromage fonde.","Couper en triangles et servir avec la salade de chou."]'::jsonb, 'Le lendemain, réchauffer à la poêle plutôt qu’au micro-ondes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tortilla', 8::numeric, null, null),
  (1, 'haricots-rouges', 2::numeric, null, null),
  (2, 'cheddar', 200::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'mais', 1::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'paprika-fume', 1::numeric, 'cc', null),
  (7, 'chou-rouge', 0.25::numeric, null, null),
  (8, 'carotte', 200::numeric, null, null),
  (9, 'citron-vert', 2::numeric, null, null),
  (10, 'coriandre', 0.5::numeric, null, null),
  (11, 'huile-olive', 2::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'quesadillas-aux-haricots-rouges-et-cheddar-salade-de-chou' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('enchiladas-aux-haricots-et-patate-douce', 'recette', 'Enchiladas aux haricots et patate douce', 'vegetarien', 'gratin', 'tortillas', array['automne', 'hiver']::text[], 4, 25, 25, null, true, true, 'plat à gratin (30 × 22 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire la patate douce en petits dés 12 min à l’eau salée.","Sauce : faire revenir l’ail 1 min dans 1 cs d’huile, ajouter le coulis, la moitié des épices, 10 cl d’eau et ½ cc de sel. Cuire 5 min.","Garniture : faire revenir l’oignon 4 min dans le reste d’huile, ajouter la patate douce, les haricots, le maïs et le reste d’épices. Écraser légèrement.","Verser un peu de sauce au fond du plat. Garnir et rouler les tortillas, les ranger serrées.","Napper du reste de sauce, couvrir de cheddar et cuire 20 min. Parsemer de coriandre."]'::jsonb, 'Se prépare à l’avance et se réchauffe très bien.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tortilla', 8::numeric, null, null),
  (1, 'patate-douce', 500::numeric, null, null),
  (2, 'haricots-noirs', 1::numeric, null, null),
  (3, 'mais', 1::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'coulis-tomate', 500::numeric, null, null),
  (7, 'cumin', 2::numeric, 'cc', null),
  (8, 'paprika-fume', 2::numeric, 'cc', null),
  (9, 'origan', 1::numeric, 'cc', null),
  (10, 'cheddar', 150::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'huile-olive', 2::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'enchiladas-aux-haricots-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pizza-aux-legumes-grilles-et-chevre', 'recette', 'Pizza aux légumes grillés et chèvre', 'vegetarien', 'pizza', 'pâte', array['ete']::text[], 4, 20, 20, null, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque à l’intérieur.","Couper courgette et aubergine en rondelles fines, les dorer 2 min de chaque côté à la poêle avec 2 cs d’huile, saler.","Mélanger le coulis avec l’origan et 1 cs d’huile.","Étaler les pâtes, napper de sauce, répartir les légumes, l’oignon rouge émincé, la mozzarella, le chèvre en rondelles et les olives.","Cuire 12 à 15 min sur la plaque chaude.","Ajouter la roquette et le reste d’huile."]'::jsonb, 'Griller les légumes avant évite une pizza détrempée.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-pizza', 2::numeric, null, null),
  (1, 'coulis-tomate', 250::numeric, null, null),
  (2, 'courgette', 300::numeric, null, null),
  (3, 'aubergine', 250::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'chevre', 150::numeric, null, null),
  (6, 'mozzarella', 125::numeric, null, null),
  (7, 'olives-noires', 40::numeric, null, null),
  (8, 'origan', 1::numeric, 'cc', null),
  (9, 'roquette', 60::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pizza-aux-legumes-grilles-et-chevre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pizza-blanche-aux-pommes-de-terre-romarin-et-reblochon', 'recette', 'Pizza blanche aux pommes de terre, romarin et reblochon', 'vegetarien', 'pizza', 'pâte', array['automne', 'hiver']::text[], 4, 20, 20, null, true, true, null, array['four']::text[], '["Préchauffer le four à 250 °C avec la plaque à l’intérieur.","Couper les pommes de terre en rondelles très fines (2 mm) et les cuire 5 min à l’eau salée. Égoutter.","Mélanger la crème de riz avec l’ail râpé, sel et poivre.","Étaler les pâtes, napper de crème, disposer les pommes de terre, l’oignon émincé, le romarin et le reblochon en tranches.","Cuire 12 à 15 min.","Servir avec la salade assaisonnée."]'::jsonb, 'Pizza façon tartiflette, réconfortante en hiver.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-pizza', 2::numeric, null, null),
  (1, 'pomme-de-terre', 400::numeric, null, null),
  (2, 'creme-riz', 150::numeric, null, null),
  (3, 'reblochon', 200::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'romarin', 1::numeric, 'cc', null),
  (6, 'ail', 1::numeric, null, null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'vinaigre', 1::numeric, 'cs', null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pizza-blanche-aux-pommes-de-terre-romarin-et-reblochon' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tarte-fine-feuilletee-aux-legumes-rotis-et-feta', 'recette', 'Tarte fine feuilletée aux légumes rôtis et feta', 'vegetarien', 'quiche', 'pâte', array['ete']::text[], 4, 20, 30, null, true, true, null, array['four']::text[], '["Préchauffer le four à 200 °C. Dérouler la pâte sur la plaque, la piquer et tracer un cadre à 1 cm du bord.","Étaler la moutarde à l’intérieur du cadre. Battre 2 œufs avec la moitié de la feta émiettée, sel et poivre, étaler sur la moutarde.","Disposer les rondelles de courgette, de tomate et d’oignon en les faisant se chevaucher. Arroser d’huile, parsemer de thym.","Badigeonner le bord avec le 3e œuf battu. Cuire 30 min.","Ajouter le reste de feta à la sortie du four.","Servir avec la salade mélangée aux pois chiches."]'::jsonb, 'La moutarde et les œufs sous les légumes empêchent la pâte de détremper.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pate-feuilletee', 1::numeric, null, null),
  (1, 'courgette', 300::numeric, null, null),
  (2, 'tomate', 300::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'feta', 150::numeric, null, null),
  (5, 'oeuf', 3::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cs', null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'pois-chiches', 1::numeric, null, null),
  (9, 'salade', 1::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tarte-fine-feuilletee-aux-legumes-rotis-et-feta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('galettes-de-sarrasin-champignons-epinards-et-oeuf', 'recette', 'Galettes de sarrasin champignons, épinards et œuf', 'vegetarien', 'galettes', 'sarrasin', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array['four']::text[], '["Faire revenir les échalotes et les champignons émincés 8 min dans 2 cs d’huile. Ajouter les épinards 1 min, saler et poivrer.","Chauffer une galette dans une grande poêle huilée, parsemer d’emmental.","Casser un œuf au centre, étaler le blanc, entourer de champignons et d’épinards.","Couvrir et cuire 3 à 4 min, puis replier les bords en carré.","Garder au chaud au four à 100 °C pendant la cuisson des autres.","Servir avec la salade assaisonnée et le persil."]'::jsonb, '6 galettes pour 4 portions. Le lendemain, réchauffer à la poêle à couvert.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'galette-sarrasin', 6::numeric, null, null),
  (1, 'oeuf', 6::numeric, null, null),
  (2, 'champignon', 400::numeric, null, null),
  (3, 'epinards-frais', 200::numeric, null, null),
  (4, 'emmental', 120::numeric, null, null),
  (5, 'echalote', 2::numeric, null, null),
  (6, 'persil', 0.5::numeric, null, null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'vinaigre', 1::numeric, 'cs', null),
  (9, 'moutarde', 1::numeric, 'cc', null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'galettes-de-sarrasin-champignons-epinards-et-oeuf' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-pates-completes-au-chou-fleur-et-cheddar', 'recette', 'Gratin de pâtes complètes au chou-fleur et cheddar', 'vegetarien', 'gratin', 'pâtes', array['automne', 'hiver']::text[], 4, 20, 25, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C.","Cuire les pâtes avec les bouquets de chou-fleur 2 min de moins que sur le paquet, ajouter les petits pois pour les 2 dernières minutes. Égoutter.","Sauce : chauffer l’huile, ajouter la farine 1 min, puis le lait en fouettant. Cuire 5 min. Hors du feu, ajouter 120 g de cheddar, la moutarde, la muscade, sel et poivre.","Mélanger les pâtes et la sauce, verser dans le plat.","Parsemer du reste de cheddar, de chapelure et de paprika. Gratiner 20 min."]'::jsonb, 'Version plus équilibrée du mac and cheese, avec des légumes et des pâtes complètes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates-completes', 280::numeric, null, null),
  (1, 'chou-fleur', 0.5::numeric, null, null),
  (2, 'lait-sans-lactose', 600::numeric, null, null),
  (3, 'farine', 40::numeric, null, null),
  (4, 'huile-olive', 3::numeric, 'cs', null),
  (5, 'cheddar', 150::numeric, null, null),
  (6, 'moutarde', 1::numeric, 'cc', null),
  (7, 'paprika', 1::numeric, 'cc', null),
  (8, 'chapelure', 30::numeric, null, null),
  (9, 'petits-pois', 200::numeric, null, null),
  (10, 'muscade', 1::numeric, 'pincee', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-pates-completes-au-chou-fleur-et-cheddar' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('lasagnes-a-la-bolognaise-de-lentilles', 'recette', 'Lasagnes à la bolognaise de lentilles', 'vegetarien', 'lasagnes', 'pâtes', array['automne', 'hiver']::text[], 4, 30, 40, 10, true, true, 'plat à lasagnes (30 × 22 cm)', array['four']::text[], '["Faire revenir l’oignon, la carotte et le céleri en petits dés 8 min dans 2 cs d’huile. Ajouter l’ail et le concentré 1 min.","Ajouter les lentilles rincées, le vin, le coulis, l’origan et 50 cl d’eau. Cuire 30 min à feu doux : les lentilles doivent être tendres et la sauce épaisse. Saler.","Béchamel : 3 cs d’huile, la farine, puis le lait en fouettant. Cuire 5 min, ajouter la muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner sauce, lasagnes et béchamel sur 3 couches.","Finir par la béchamel, la mozzarella et le parmesan. Cuire 35 à 40 min.","Laisser reposer 10 min avant de couper."]'::jsonb, 'La bolognaise de lentilles se fait en double : une moitié pour les lasagnes, l’autre congelée pour des spaghetti.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lasagnes', 250::numeric, null, null),
  (1, 'lentilles-vertes', 200::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'celeri', 2::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'ail', 2::numeric, null, null),
  (6, 'coulis-tomate', 700::numeric, null, null),
  (7, 'concentre-tomate', 30::numeric, null, null),
  (8, 'vin-rouge', 100::numeric, null, null),
  (9, 'origan', 1::numeric, 'cc', null),
  (10, 'lait-sans-lactose', 500::numeric, null, null),
  (11, 'farine', 40::numeric, null, null),
  (12, 'huile-olive', 5::numeric, 'cs', null),
  (13, 'mozzarella', 125::numeric, null, null),
  (14, 'parmesan', 40::numeric, null, null),
  (15, 'muscade', 1::numeric, 'pincee', null),
  (16, 'sel', 1::numeric, 'cc', null),
  (17, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'lasagnes-a-la-bolognaise-de-lentilles' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pasta-e-fagioli-pates-aux-haricots-blancs-et-romarin', 'recette', 'Pasta e fagioli (pâtes aux haricots blancs et romarin)', 'vegetarien', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, la carotte et le céleri en petits dés 8 min dans 2 cs d’huile. Ajouter l’ail, le romarin et le piment 1 min.","Ajouter les tomates, les haricots rincés, le bouillon et 1 L d’eau. Cuire 10 min.","Écraser un tiers des haricots dans la casserole pour lier.","Ajouter les pâtes et cuire selon le paquet, en remuant souvent : le plat doit rester entre la soupe et les pâtes en sauce.","Ajouter les épinards, le parmesan et le reste d’huile."]'::jsonb, 'Plat paysan italien, très rassasiant. Il épaissit en refroidissant : ajouter de l’eau en réchauffant.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 250::numeric, null, null),
  (1, 'haricots-blancs', 2::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'carotte', 150::numeric, null, null),
  (4, 'celeri', 2::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 3::numeric, null, null),
  (7, 'romarin', 1::numeric, 'cc', null),
  (8, 'bouillon', 1::numeric, null, null),
  (9, 'parmesan', 50::numeric, null, null),
  (10, 'epinards-frais', 100::numeric, null, null),
  (11, 'piment', 1::numeric, 'pincee', null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pasta-e-fagioli-pates-aux-haricots-blancs-et-romarin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-au-pesto-de-roquette-et-noix-brocoli', 'recette', 'Pâtes au pesto de roquette et noix, brocoli', 'vegetarien', 'pates', 'pâtes', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array['mixeur']::text[], '["Pesto : mixer la roquette, les noix, le parmesan, l’ail, le zeste du citron, 5 cs d’huile, une pincée de sel et 3 cs d’eau.","Cuire les pâtes. Ajouter le brocoli en petits bouquets 4 min avant la fin.","Réchauffer les haricots blancs rincés 2 min dans le reste d’huile.","Égoutter en gardant un peu d’eau de cuisson.","Mélanger pâtes, brocoli, haricots et pesto, détendre avec un peu d’eau de cuisson. Ajouter le jus du citron."]'::jsonb, 'Le pesto se garde 3 jours au frigo, couvert d’un film d’huile.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 320::numeric, null, null),
  (1, 'roquette', 100::numeric, null, null),
  (2, 'noix', 50::numeric, null, null),
  (3, 'parmesan', 50::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'citron', 1::numeric, null, null),
  (6, 'brocoli', 400::numeric, null, null),
  (7, 'haricots-blancs', 1::numeric, null, null),
  (8, 'huile-olive', 6::numeric, 'cs', null),
  (9, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-au-pesto-de-roquette-et-noix-brocoli' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('orzo-cremeux-aux-champignons-et-petits-pois', 'recette', 'Orzo crémeux aux champignons et petits pois', 'vegetarien', 'pates', 'pâtes', array['automne', 'hiver']::text[], 4, 10, 20, null, true, true, null, array[]::text[], '["Faire dorer les champignons émincés 6 min à feu vif dans 2 cs d’huile, réserver.","Faire suer les échalotes et l’ail dans le reste d’huile, ajouter l’orzo et remuer 1 min.","Verser le vin, puis 80 cl d’eau chaude avec le bouillon et le thym. Cuire 12 min en remuant souvent, comme une pasta qui absorbe son bouillon.","Ajouter les petits pois et les champignons 3 min avant la fin.","Hors du feu, ajouter la crème de riz et le parmesan, poivrer.","Servir avec un œuf poché ou mollet (6 min) par personne et le persil."]'::jsonb, 'Plat crémeux, prêt en 30 min. L’œuf apporte les protéines.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'orzo', 280::numeric, null, null),
  (1, 'champignon', 400::numeric, null, null),
  (2, 'petits-pois', 250::numeric, null, null),
  (3, 'echalote', 2::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'vin-blanc', 100::numeric, null, null),
  (6, 'bouillon', 2::numeric, null, null),
  (7, 'parmesan', 60::numeric, null, null),
  (8, 'creme-riz', 100::numeric, null, null),
  (9, 'oeuf', 4::numeric, null, null),
  (10, 'thym', 1::numeric, 'cc', null),
  (11, 'persil', 0.5::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'orzo-cremeux-aux-champignons-et-petits-pois' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gnocchis-au-potimarron-noix-et-romarin', 'recette', 'Gnocchis au potimarron, noix et romarin', 'vegetarien', 'poelee', 'gnocchis', array['automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array['four']::text[], '["Préchauffer le four à 210 °C. Couper le potimarron en cubes (la peau se mange), l’oignon en quartiers.","Les rôtir 20 min avec 2 cs d’huile, le romarin et le sel.","Dorer les gnocchis 6 à 8 min dans le reste d’huile.","Ajouter les épinards 1 min, puis le potimarron rôti.","Servir avec le chèvre émietté et les noix concassées, poivrer."]'::jsonb, 'Le potimarron n’a pas besoin d’être épluché.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'gnocchi', 600::numeric, null, null),
  (1, 'potimarron', 600::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'noix', 40::numeric, null, null),
  (4, 'romarin', 1::numeric, 'cc', null),
  (5, 'chevre', 120::numeric, null, null),
  (6, 'epinards-frais', 100::numeric, null, null),
  (7, 'huile-olive', 3::numeric, 'cs', null),
  (8, 'sel', 1::numeric, 'cc', null),
  (9, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gnocchis-au-potimarron-noix-et-romarin' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('veloute-de-potimarron-pois-chiches-rotis-et-tartines-au-fromage', 'recette', 'Velouté de potimarron, pois chiches rôtis et tartines au fromage', 'vegetarien', 'soupe', 'pain', array['automne', 'hiver']::text[], 4, 15, 30, null, true, true, null, array['mixeur']::text[], '["Préchauffer le four à 200 °C. Rôtir les pois chiches égouttés et séchés 25 min avec 1 cs d’huile, le paprika et une pincée de sel.","Faire revenir l’oignon dans 1 cs d’huile, ajouter le potimarron et la carotte en morceaux, le gingembre, le bouillon et 90 cl d’eau. Cuire 25 min.","Mixer avec le lait de coco. Saler.","Tartines : poser le comté sur les tranches de pain et gratiner 5 min au four.","Servir le velouté avec les pois chiches croustillants, les graines de courge et les tartines."]'::jsonb, 'Les pois chiches rôtis et le fromage font de la soupe un repas complet. Le velouté se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'potimarron', 1000::numeric, null, null),
  (1, 'oignon', 1::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'lait-coco', 200::numeric, null, null),
  (4, 'bouillon', 1::numeric, null, null),
  (5, 'gingembre', 10::numeric, null, null),
  (6, 'pois-chiches', 1::numeric, null, null),
  (7, 'paprika-fume', 1::numeric, 'cc', null),
  (8, 'pain-campagne', 250::numeric, null, null),
  (9, 'comte', 120::numeric, null, null),
  (10, 'graines-courge', 30::numeric, null, null),
  (11, 'huile-olive', 3::numeric, 'cs', null),
  (12, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'veloute-de-potimarron-pois-chiches-rotis-et-tartines-au-fromage' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-a-l-oignon-gratinee-au-comte', 'recette', 'Soupe à l’oignon gratinée au comté', 'vegetarien', 'soupe', 'pain', array['hiver']::text[], 4, 15, 60, null, true, true, null, array['four']::text[], '["Émincer finement les oignons. Les faire fondre 40 min à feu doux dans l’huile, en remuant de temps en temps : ils doivent devenir brun doré (c’est là que se fait le goût).","Saupoudrer de farine, remuer 2 min, verser le vin blanc.","Ajouter 1,2 L d’eau, le bouillon, le thym et le laurier. Cuire 15 min.","Préchauffer le gril du four. Pocher les œufs 3 min dans la soupe frémissante.","Verser la soupe dans des bols allant au four avec un œuf, couvrir de pain grillé et de comté.","Gratiner 5 min. Servir avec la salade."]'::jsonb, 'La patience sur les oignons est le secret. Sans bols allant au four, gratiner les tartines à part.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oignon', 6::numeric, null, null),
  (1, 'farine', 1::numeric, 'cs', null),
  (2, 'vin-blanc', 150::numeric, null, null),
  (3, 'bouillon', 2::numeric, null, null),
  (4, 'thym', 1::numeric, 'cc', null),
  (5, 'laurier', 1::numeric, null, null),
  (6, 'pain-campagne', 250::numeric, null, null),
  (7, 'comte', 150::numeric, null, null),
  (8, 'oeuf', 4::numeric, null, null),
  (9, 'salade', 1::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-a-l-oignon-gratinee-au-comte' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('harira-soupe-marocaine-aux-lentilles-et-pois-chiches', 'recette', 'Harira (soupe marocaine aux lentilles et pois chiches)', 'vegetarien', 'soupe', 'légumineuses', array['automne', 'hiver']::text[], 4, 15, 45, null, true, true, null, array[]::text[], '["Faire revenir l’oignon et le céleri hachés 5 min dans l’huile avec les épices.","Ajouter les lentilles rincées, les tomates, le concentré, la moitié des herbes hachées et 1,5 L d’eau. Cuire 30 min.","Ajouter les pois chiches et les pâtes (vermicelles ou petites pâtes), cuire 8 min.","Délayer la farine dans 10 cl d’eau froide, verser en remuant et cuire 3 min : la soupe devient veloutée.","Ajouter le reste des herbes, le sel et le jus du citron. Servir avec le pain."]'::jsonb, 'Soupe complète traditionnelle du ramadan, servie avec des dattes. Se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-vertes', 150::numeric, null, null),
  (1, 'pois-chiches', 1::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'concentre-tomate', 30::numeric, null, null),
  (4, 'oignon', 1::numeric, null, null),
  (5, 'celeri', 2::numeric, null, null),
  (6, 'coriandre', 1::numeric, null, null),
  (7, 'persil', 1::numeric, null, null),
  (8, 'gingembre-moulu', 1::numeric, 'cc', null),
  (9, 'curcuma', 1::numeric, 'cc', null),
  (10, 'cannelle', 0.5::numeric, 'cc', null),
  (11, 'pates', 120::numeric, null, null),
  (12, 'farine', 2::numeric, 'cs', null),
  (13, 'citron', 1::numeric, null, null),
  (14, 'pain-campagne', 200::numeric, null, null),
  (15, 'huile-olive', 2::numeric, 'cs', null),
  (16, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'harira-soupe-marocaine-aux-lentilles-et-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('soupe-miso-aux-soba-et-tofu', 'recette', 'Soupe miso aux soba et tofu', 'vegetarien', 'soupe', 'nouilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 10, 15, null, true, true, null, array[]::text[], '["Cuire les œufs 7 min, les écaler.","Cuire les soba selon le paquet, les rincer à l’eau froide.","Porter 1,5 L d’eau à frémissement avec le gingembre en lamelles, les champignons émincés et la carotte en fines rondelles. Cuire 5 min.","Ajouter le tofu en cubes et les épinards 2 min.","Hors du feu, délayer le miso dans une louche de bouillon et le reverser avec la sauce soja et l’huile de sésame.","Répartir les soba dans les bols, verser la soupe, ajouter l’œuf, l’oignon nouveau et le sésame."]'::jsonb, 'Un bouillon léger mais complet. Nouilles et bouillon séparés pour le lendemain.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'soba', 250::numeric, null, null),
  (1, 'tofu', 300::numeric, null, null),
  (2, 'miso', 4::numeric, 'cs', null),
  (3, 'champignon', 200::numeric, null, null),
  (4, 'epinards-frais', 150::numeric, null, null),
  (5, 'carotte', 150::numeric, null, null),
  (6, 'oignon-nouveau', 3::numeric, null, null),
  (7, 'gingembre', 15::numeric, null, null),
  (8, 'sauce-soja', 2::numeric, 'cs', null),
  (9, 'oeuf', 4::numeric, null, null),
  (10, 'huile-sesame', 1::numeric, 'cs', null),
  (11, 'graines-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'soupe-miso-aux-soba-et-tofu' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('garbure-vegetarienne-soupe-de-chou-et-haricots', 'recette', 'Garbure végétarienne (soupe de chou et haricots)', 'vegetarien', 'soupe', 'haricots', array['hiver']::text[], 4, 20, 50, null, true, true, null, array[]::text[], '["Faire revenir l’oignon, le poireau et l’ail 5 min dans l’huile dans un grand faitout.","Ajouter les carottes, le navet et les pommes de terre en morceaux, le thym, le laurier, le bouillon et 1,8 L d’eau. Cuire 20 min.","Ajouter le chou émincé et les haricots rincés, cuire encore 25 min : la soupe doit être épaisse.","Poivrer et saler si besoin.","Servir sur une tranche de pain grillé couverte de comté râpé."]'::jsonb, 'Soupe paysanne du Sud-Ouest. Encore meilleure le lendemain ; se congèle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'chou-vert', 0.5::numeric, null, null),
  (1, 'haricots-blancs', 2::numeric, null, null),
  (2, 'pomme-de-terre', 500::numeric, null, null),
  (3, 'carotte', 300::numeric, null, null),
  (4, 'navet', 200::numeric, null, null),
  (5, 'poireau', 1::numeric, null, null),
  (6, 'oignon', 1::numeric, null, null),
  (7, 'ail', 3::numeric, null, null),
  (8, 'thym', 1::numeric, 'cc', null),
  (9, 'laurier', 2::numeric, null, null),
  (10, 'bouillon', 2::numeric, null, null),
  (11, 'pain-campagne', 200::numeric, null, null),
  (12, 'comte', 80::numeric, null, null),
  (13, 'huile-olive', 3::numeric, 'cs', null),
  (14, 'sel', 0.5::numeric, 'cc', null),
  (15, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'garbure-vegetarienne-soupe-de-chou-et-haricots' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-lentilles-betterave-et-chevre', 'recette', 'Salade de lentilles, betterave et chèvre', 'vegetarien', 'salade', 'lentilles', array['automne', 'hiver']::text[], 4, 15, 25, null, true, false, null, array[]::text[], '["Cuire les lentilles 25 min dans 3 fois leur volume d’eau, saler en fin de cuisson, égoutter.","Cuire les œufs 9 min.","Vinaigrette : moutarde, vinaigre balsamique, huile, sel et poivre. Y faire mariner l’oignon rouge émincé.","Mélanger les lentilles tièdes avec la vinaigrette.","Ajouter la betterave en dés, la roquette, le chèvre émietté, les noix et les œufs en quartiers."]'::jsonb, 'Les lentilles assaisonnées tièdes absorbent mieux la vinaigrette.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-vertes', 250::numeric, null, null),
  (1, 'betterave', 400::numeric, null, null),
  (2, 'chevre', 150::numeric, null, null),
  (3, 'noix', 40::numeric, null, null),
  (4, 'roquette', 100::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'oeuf', 4::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cs', null),
  (8, 'vinaigre-balsamique', 2::numeric, 'cs', null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-lentilles-betterave-et-chevre' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('taboule-de-boulgour-aux-pois-chiches-et-feta', 'recette', 'Taboulé de boulgour aux pois chiches et feta', 'vegetarien', 'salade', 'boulgour', array['printemps', 'ete']::text[], 4, 25, 10, null, true, false, null, array[]::text[], '["Cuire le boulgour 10 min dans 1,5 fois son volume d’eau salée, l’étaler pour refroidir.","Couper le concombre et les tomates en dés, émincer finement l’oignon rouge.","Hacher le persil et la menthe.","Vinaigrette : jus des citrons, huile, cumin, sel.","Mélanger le boulgour, les pois chiches, les légumes, les herbes et la vinaigrette. Laisser reposer 15 min.","Ajouter la feta en dés au moment de servir."]'::jsonb, 'Le taboulé est meilleur après quelques heures au frigo.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'boulgour', 220::numeric, null, null),
  (1, 'pois-chiches', 2::numeric, null, null),
  (2, 'feta', 150::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'tomate', 400::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'persil', 1::numeric, null, null),
  (7, 'menthe', 1::numeric, null, null),
  (8, 'citron', 2::numeric, null, null),
  (9, 'cumin', 0.5::numeric, 'cc', null),
  (10, 'huile-olive', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'taboule-de-boulgour-aux-pois-chiches-et-feta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-de-riz-complet-haricots-noirs-mais-et-avocat', 'recette', 'Salade de riz complet, haricots noirs, maïs et avocat', 'vegetarien', 'salade', 'riz', array['ete']::text[], 4, 20, 30, null, true, false, null, array[]::text[], '["Cuire le riz complet 30 min dans 2,5 fois son volume d’eau salée, le rincer à l’eau froide.","Vinaigrette : jus des citrons verts, huile, cumin, sel.","Rincer les haricots noirs, égoutter le maïs, couper les tomates en deux et l’oignon en petits dés.","Mélanger le riz, les haricots, le maïs, les tomates, l’oignon, la coriandre et la vinaigrette.","Ajouter l’avocat en dés et la feta au moment de servir."]'::jsonb, 'Riz complet et haricots associent céréale et légumineuse : protéines complètes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz-complet', 250::numeric, null, null),
  (1, 'haricots-noirs', 2::numeric, null, null),
  (2, 'mais', 1::numeric, null, null),
  (3, 'avocat', 2::numeric, null, null),
  (4, 'tomate-cerise', 250::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'coriandre', 1::numeric, null, null),
  (7, 'citron-vert', 3::numeric, null, null),
  (8, 'cumin', 1::numeric, 'cc', null),
  (9, 'feta', 100::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-de-riz-complet-haricots-noirs-mais-et-avocat' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-grecque-d-orzo-aux-pois-chiches', 'recette', 'Salade grecque d’orzo aux pois chiches', 'vegetarien', 'salade', 'pâtes', array['ete']::text[], 4, 20, 10, null, true, false, null, array[]::text[], '["Cuire l’orzo 9 min, le rincer à l’eau froide et le mélanger avec 1 cs d’huile.","Couper le concombre en dés, les tomates en deux, l’oignon en fines lamelles.","Vinaigrette : jus du citron, vinaigre, 4 cs d’huile, origan, sel.","Mélanger l’orzo, les pois chiches, les légumes, les olives et la vinaigrette.","Ajouter la feta en cubes."]'::jsonb, 'Toutes les saveurs de la salade grecque, en plat complet.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'orzo', 250::numeric, null, null),
  (1, 'pois-chiches', 1::numeric, null, null),
  (2, 'feta', 200::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'tomate-cerise', 300::numeric, null, null),
  (5, 'oignon-rouge', 1::numeric, null, null),
  (6, 'olives-noires', 80::numeric, null, null),
  (7, 'origan', 1::numeric, 'cc', null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'vinaigre', 1::numeric, 'cs', null),
  (10, 'huile-olive', 5::numeric, 'cs', null),
  (11, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-grecque-d-orzo-aux-pois-chiches' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-d-epeautre-asperges-feves-et-oeuf-mollet', 'recette', 'Salade d’épeautre, asperges, fèves et œuf mollet', 'vegetarien', 'salade', 'épeautre', array['printemps']::text[], 4, 20, 35, null, true, false, null, array[]::text[], '["Cuire le petit épeautre 30 min dans l’eau salée, l’égoutter.","Couper le bas dur des asperges et les tronçonner. Les cuire 4 min à l’eau bouillante salée avec les fèves, puis les rafraîchir.","Cuire les œufs 6 min 30, les refroidir et les écaler.","Vinaigrette : jus du citron, moutarde, huile, sel et poivre.","Mélanger l’épeautre, les asperges, les fèves, les radis en rondelles, la ciboulette et la vinaigrette.","Servir avec l’œuf mollet coupé en deux et des copeaux de parmesan."]'::jsonb, 'Salade de printemps, quand les asperges sont de saison (avril à juin).', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'epeautre', 220::numeric, null, null),
  (1, 'asperge', 400::numeric, null, null),
  (2, 'feves', 300::numeric, null, null),
  (3, 'oeuf', 4::numeric, null, null),
  (4, 'radis', 1::numeric, null, null),
  (5, 'parmesan', 40::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'moutarde', 1::numeric, 'cc', null),
  (8, 'ciboulette', 0.5::numeric, null, null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-d-epeautre-asperges-feves-et-oeuf-mollet' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('salade-tiede-de-sarrasin-champignons-rotis-et-noix', 'recette', 'Salade tiède de sarrasin, champignons rôtis et noix', 'vegetarien', 'salade', 'sarrasin', array['automne']::text[], 4, 15, 25, null, true, false, null, array['four']::text[], '["Préchauffer le four à 210 °C. Couper la courge en cubes, les champignons en quartiers, l’oignon en lamelles. Rôtir 25 min avec 3 cs d’huile, le thym et le sel.","Griller le sarrasin 2 min à sec, puis le cuire 12 min dans 2 fois son volume d’eau salée. Égoutter.","Vinaigrette : vinaigre balsamique, miel, reste d’huile, sel.","Mélanger le sarrasin, les légumes rôtis, la roquette et la vinaigrette.","Parsemer de chèvre et de noix concassées."]'::jsonb, 'Se mange tiède ou froid. Le sarrasin est sans gluten et riche en fibres.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'sarrasin', 220::numeric, null, null),
  (1, 'champignon', 500::numeric, null, null),
  (2, 'butternut', 500::numeric, null, null),
  (3, 'oignon-rouge', 1::numeric, null, null),
  (4, 'noix', 50::numeric, null, null),
  (5, 'roquette', 100::numeric, null, null),
  (6, 'chevre', 150::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'vinaigre-balsamique', 2::numeric, 'cs', null),
  (9, 'miel', 1::numeric, 'cc', null),
  (10, 'huile-olive', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'salade-tiede-de-sarrasin-champignons-rotis-et-noix' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('panzanella-aux-haricots-blancs-et-tomates', 'recette', 'Panzanella aux haricots blancs et tomates', 'vegetarien', 'salade', 'pain', array['ete']::text[], 4, 20, 10, null, true, false, null, array[]::text[], '["Couper le pain rassis en gros cubes, les dorer 8 min à la poêle avec 2 cs d’huile et l’ail écrasé.","Couper les tomates en morceaux, les saler et les laisser rendre leur jus 10 min dans un saladier.","Ajouter le vinaigre et le reste d’huile au jus des tomates.","Ajouter le pain, les haricots rincés, le concombre en dés, l’oignon émincé et les câpres. Mélanger et attendre 10 min que le pain s’imbibe.","Ajouter la mozzarella déchirée et le basilic."]'::jsonb, 'Recette toscane anti-gaspi pour le pain rassis. Faite le matin, elle est parfaite le midi.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pain-campagne', 300::numeric, null, null),
  (1, 'tomate', 800::numeric, null, null),
  (2, 'haricots-blancs', 2::numeric, null, null),
  (3, 'concombre', 1::numeric, null, null),
  (4, 'oignon-rouge', 1::numeric, null, null),
  (5, 'mozzarella', 250::numeric, null, null),
  (6, 'basilic', 1::numeric, null, null),
  (7, 'capres', 1::numeric, 'cs', null),
  (8, 'vinaigre', 2::numeric, 'cs', null),
  (9, 'ail', 1::numeric, null, null),
  (10, 'huile-olive', 6::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'panzanella-aux-haricots-blancs-et-tomates' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('bowl-de-riz-complet-tofu-marine-et-sauce-cacahuete', 'recette', 'Bowl de riz complet, tofu mariné et sauce cacahuète', 'vegetarien', 'bol', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 30, null, true, false, null, array[]::text[], '["Cuire le riz complet 30 min.","Couper le tofu pressé en cubes et le mariner 15 min avec 2 cs de sauce soja, le gingembre et l’ail râpés.","Le dorer 8 min dans l’huile.","Sauce : beurre de cacahuète, jus d’1 citron vert, miel, 2 cs de sauce soja et 4 cs d’eau chaude.","Cuire les edamame 4 min. Émincer le chou, râper la carotte, couper le concombre.","Composer les bols et napper de sauce. Parsemer de cacahuètes et de coriandre."]'::jsonb, 'Se mange tiède ou froid. La sauce se garde 4 jours.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz-complet', 250::numeric, null, null),
  (1, 'tofu', 400::numeric, null, null),
  (2, 'sauce-soja', 4::numeric, 'cs', null),
  (3, 'gingembre', 15::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'chou-rouge', 0.25::numeric, null, null),
  (6, 'carotte', 200::numeric, null, null),
  (7, 'edamame', 200::numeric, null, null),
  (8, 'concombre', 1::numeric, null, null),
  (9, 'beurre-cacahuete', 60::numeric, null, null),
  (10, 'citron-vert', 2::numeric, null, null),
  (11, 'miel', 1::numeric, 'cs', null),
  (12, 'coriandre', 0.5::numeric, null, null),
  (13, 'cacahuetes', 30::numeric, null, null),
  (14, 'huile-neutre', 2::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'bowl-de-riz-complet-tofu-marine-et-sauce-cacahuete' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('curry-d-oeufs-durs-au-lait-de-coco', 'recette', 'Curry d’œufs durs au lait de coco', 'vegetarien', 'curry', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, null, true, true, null, array[]::text[], '["Cuire les œufs 9 min, les écaler et les entailler légèrement en croix.","Faire revenir les oignons 8 min dans l’huile, ajouter l’ail, le gingembre et les épices 1 min.","Ajouter les tomates et le lait de coco, saler et cuire 10 min.","Ajouter les œufs, les petits pois et les épinards, cuire 5 min.","Cuire le riz.","Servir avec la coriandre."]'::jsonb, 'Plat indien (egg curry) très économique et riche en protéines.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'oeuf', 8::numeric, null, null),
  (1, 'lait-coco', 400::numeric, null, null),
  (2, 'tomates-concassees', 1::numeric, null, null),
  (3, 'oignon', 2::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'curry', 2::numeric, 'cc', null),
  (7, 'curcuma', 1::numeric, 'cc', null),
  (8, 'garam-masala', 1::numeric, 'cc', null),
  (9, 'petits-pois', 250::numeric, null, null),
  (10, 'epinards-frais', 100::numeric, null, null),
  (11, 'coriandre', 0.5::numeric, null, null),
  (12, 'riz', 280::numeric, null, null),
  (13, 'huile-neutre', 2::numeric, 'cs', null),
  (14, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'curry-d-oeufs-durs-au-lait-de-coco' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('rosti-de-legumes-oeufs-au-plat-et-salade', 'recette', 'Rösti de légumes, œufs au plat et salade', 'vegetarien', 'galettes', 'pommes de terre', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 25, 25, null, true, true, null, array['four']::text[], '["Râper les pommes de terre, la carotte, la courgette et l’oignon. Les presser fortement dans un torchon pour retirer l’eau.","Mélanger avec 2 œufs, la farine, l’emmental, le sel et le poivre.","Former des galettes de 1 cm d’épaisseur et les cuire 5 min de chaque côté dans l’huile à feu moyen, jusqu’à ce qu’elles soient bien dorées.","Les garder au chaud au four à 120 °C.","Cuire les 4 œufs restants au plat.","Servir les rösti avec l’œuf et la salade assaisonnée."]'::jsonb, 'Bien presser les légumes râpés : c’est ce qui rend les galettes croustillantes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 700::numeric, null, null),
  (1, 'carotte', 200::numeric, null, null),
  (2, 'courgette', 200::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'oeuf', 6::numeric, null, null),
  (5, 'farine', 2::numeric, 'cs', null),
  (6, 'emmental', 80::numeric, null, null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'vinaigre', 1::numeric, 'cs', null),
  (10, 'huile-neutre', 5::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'rosti-de-legumes-oeufs-au-plat-et-salade' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pancakes-de-pois-chiche-aux-legumes-sauce-soja-nature', 'recette', 'Pancakes de pois chiche aux légumes, sauce soja nature', 'vegetarien', 'galettes', 'légumineuses', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 25, 10, true, true, null, array[]::text[], '["Fouetter la farine de pois chiche avec 50 cl d’eau, le cumin, le curcuma, la levure et le sel. Laisser reposer 10 min.","Râper la courgette (la presser) et la carotte, émincer les oignons et les épinards. Les ajouter à la pâte.","Cuire des louches de pâte 3 min de chaque côté dans une poêle huilée.","Sauce : yaourt au soja, jus d’½ citron, menthe ciselée, sel.","Servir les pancakes avec la sauce et la salade assaisonnée du reste de citron et d’huile."]'::jsonb, 'Sans gluten et riches en protéines végétales. Se réchauffent à la poêle.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'farine-pois-chiche', 320::numeric, null, null),
  (1, 'courgette', 300::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'oignon-nouveau', 3::numeric, null, null),
  (4, 'epinards-frais', 100::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'curcuma', 0.5::numeric, 'cc', null),
  (7, 'levure', 1::numeric, 'cc', null),
  (8, 'soja-nature', 200::numeric, null, null),
  (9, 'citron', 1::numeric, null, null),
  (10, 'menthe', 0.5::numeric, null, null),
  (11, 'salade', 1::numeric, null, null),
  (12, 'huile-olive', 4::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pancakes-de-pois-chiche-aux-legumes-sauce-soja-nature' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('burgers-de-haricots-noirs-et-patate-douce', 'recette', 'Burgers de haricots noirs et patate douce', 'vegetarien', 'burger', 'pain', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 30, 20, 15, true, true, null, array[]::text[], '["Cuire la patate douce en cubes 12 min à l’eau, l’égoutter.","Écraser les haricots noirs rincés et bien égouttés avec la patate douce, l’oignon râpé, l’ail, les épices, les flocons d’avoine et le sel. La pâte doit se tenir ; ajouter des flocons si elle colle trop.","Former 4 galettes et les laisser 15 min au frais.","Les cuire 4 min de chaque côté dans l’huile à feu moyen. Poser le cheddar la dernière minute, à couvert.","Toaster les pains, garnir de salade, galette, tomate et avocat."]'::jsonb, 'Les galettes se congèlent crues, séparées par du papier cuisson. Choisir des pains sans lait.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'haricots-noirs', 2::numeric, null, null),
  (1, 'patate-douce', 300::numeric, null, null),
  (2, 'flocons-avoine', 60::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 1::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'paprika-fume', 1::numeric, 'cc', null),
  (7, 'pain-burger', 4::numeric, null, null),
  (8, 'cheddar', 80::numeric, null, null),
  (9, 'tomate', 200::numeric, null, null),
  (10, 'salade', 0.5::numeric, null, null),
  (11, 'avocat', 1::numeric, null, null),
  (12, 'huile-olive', 3::numeric, 'cs', null),
  (13, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'burgers-de-haricots-noirs-et-patate-douce' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('aubergines-farcies-aux-lentilles-et-feta', 'recette', 'Aubergines farcies aux lentilles et feta', 'vegetarien', 'farci', 'boulgour', array['ete']::text[], 4, 25, 40, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Couper les aubergines en deux, quadriller la chair, arroser de 2 cs d’huile et saler. Les rôtir 25 min face coupée vers le haut.","Faire revenir l’oignon et l’ail dans 1 cs d’huile, ajouter les épices, les lentilles rincées, les tomates et 20 cl d’eau. Cuire 15 min.","Creuser les aubergines en laissant 1 cm, hacher la chair et l’ajouter aux lentilles.","Remplir les aubergines, parsemer de feta et remettre 15 min au four.","Cuire le boulgour, le mélanger avec la menthe et le reste d’huile.","Servir les aubergines sur le boulgour."]'::jsonb, 'Les lentilles corail fondent et lient la farce.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'aubergine', 1000::numeric, null, null),
  (1, 'lentilles-corail', 120::numeric, null, null),
  (2, 'oignon', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'tomates-concassees', 1::numeric, null, null),
  (5, 'cumin', 1::numeric, 'cc', null),
  (6, 'cannelle', 0.5::numeric, 'cc', null),
  (7, 'feta', 150::numeric, null, null),
  (8, 'menthe', 0.5::numeric, null, null),
  (9, 'boulgour', 180::numeric, null, null),
  (10, 'huile-olive', 4::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'aubergines-farcies-aux-lentilles-et-feta' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('potimarron-farci-au-boulgour-champignons-et-noix', 'recette', 'Potimarron farci au boulgour, champignons et noix', 'vegetarien', 'farci', 'boulgour', array['automne']::text[], 4, 25, 50, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Couper 2 petits potimarrons en deux, retirer les graines. Les huiler, saler et les rôtir 30 min face coupée vers le bas.","Cuire le boulgour dans 1,5 fois son volume d’eau avec le bouillon, 12 min.","Faire revenir l’oignon, l’ail et les champignons hachés 8 min dans l’huile avec le thym. Ajouter les épinards 1 min.","Mélanger le boulgour, les champignons, les noix concassées et la moitié du chèvre. Poivrer.","Remplir les potimarrons, couvrir du reste de chèvre et cuire encore 20 min."]'::jsonb, 'Un demi-potimarron par portion. Spectaculaire et facile.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'potimarron', 1600::numeric, null, null),
  (1, 'boulgour', 150::numeric, null, null),
  (2, 'champignon', 300::numeric, null, null),
  (3, 'oignon', 1::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'noix', 40::numeric, null, null),
  (6, 'chevre', 150::numeric, null, null),
  (7, 'thym', 1::numeric, 'cc', null),
  (8, 'epinards-frais', 100::numeric, null, null),
  (9, 'bouillon', 1::numeric, null, null),
  (10, 'huile-olive', 3::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null),
  (12, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'potimarron-farci-au-boulgour-champignons-et-noix' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('gratin-de-blettes-pommes-de-terre-et-comte', 'recette', 'Gratin de blettes, pommes de terre et comté', 'vegetarien', 'gratin', 'pommes de terre', array['automne']::text[], 4, 25, 40, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 190 °C. Cuire les pommes de terre en rondelles 10 min à l’eau salée.","Séparer les côtes et les feuilles des blettes. Couper les côtes en tronçons et les cuire 8 min à l’eau salée, ajouter les feuilles émincées 2 min. Bien égoutter.","Faire revenir les blettes et l’ail 3 min dans 2 cs d’huile.","Fouetter les œufs, le lait, la farine, la muscade, le sel, le poivre et la moitié du comté.","Dans le plat huilé, alterner pommes de terre, blettes et pois chiches. Verser l’appareil et couvrir du reste de comté.","Cuire 30 min."]'::jsonb, 'Les blettes se remplacent par des épinards.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'blettes', 800::numeric, null, null),
  (1, 'pomme-de-terre', 700::numeric, null, null),
  (2, 'oeuf', 3::numeric, null, null),
  (3, 'lait-sans-lactose', 400::numeric, null, null),
  (4, 'farine', 30::numeric, null, null),
  (5, 'comte', 150::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'muscade', 1::numeric, 'pincee', null),
  (8, 'pois-chiches', 1::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'gratin-de-blettes-pommes-de-terre-et-comte' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('tartiflette-aux-champignons', 'recette', 'Tartiflette aux champignons', 'vegetarien', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 20, 40, null, true, true, 'plat à gratin (30 × 20 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les pommes de terre en rondelles épaisses 12 min à l’eau salée.","Faire dorer les oignons et les champignons émincés 10 min dans 2 cs d’huile avec le thym. Déglacer au vin blanc.","Frotter le plat avec l’ail, alterner pommes de terre et champignons, poivrer.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut.","Cuire 25 min jusqu’à ce que le fromage soit fondu et doré.","Servir avec la salade bien vinaigrée."]'::jsonb, 'Les champignons remplacent les lardons. Plat riche : une grosse salade à côté.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1000::numeric, null, null),
  (1, 'champignon', 500::numeric, null, null),
  (2, 'oignon', 2::numeric, null, null),
  (3, 'reblochon', 450::numeric, null, null),
  (4, 'vin-blanc', 100::numeric, null, null),
  (5, 'ail', 1::numeric, null, null),
  (6, 'thym', 1::numeric, 'cc', null),
  (7, 'salade', 1::numeric, null, null),
  (8, 'vinaigre', 1::numeric, 'cs', null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'tartiflette-aux-champignons' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('mujaddara-lentilles-boulgour-et-oignons-frits', 'recette', 'Mujaddara (lentilles, boulgour et oignons frits)', 'vegetarien', 'riz-plat', 'lentilles', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 40, null, true, true, null, array[]::text[], '["Cuire les lentilles 15 min dans 1 L d’eau.","Émincer très finement les oignons et les faire frire 20 à 25 min dans 5 cs d’huile à feu moyen, jusqu’à ce qu’ils soient bruns et croustillants. Les égoutter en gardant l’huile.","Ajouter le boulgour, le cumin, la cannelle et le sel aux lentilles avec leur eau (il doit en rester juste au-dessus). Couvrir et cuire 12 min à feu doux.","Mélanger avec 2 cs d’huile parfumée aux oignons et la moitié des oignons.","Sauce : yaourt au soja, concombre râpé, menthe, ail râpé, jus de citron, sel.","Servir couvert du reste d’oignons croustillants, avec la sauce."]'::jsonb, 'Plat libanais très économique. Les oignons croustillants font tout : ne pas les presser.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'lentilles-vertes', 200::numeric, null, null),
  (1, 'boulgour', 150::numeric, null, null),
  (2, 'oignon', 4::numeric, null, null),
  (3, 'cumin', 2::numeric, 'cc', null),
  (4, 'cannelle', 0.5::numeric, 'cc', null),
  (5, 'soja-nature', 200::numeric, null, null),
  (6, 'concombre', 1::numeric, null, null),
  (7, 'menthe', 0.5::numeric, null, null),
  (8, 'citron', 1::numeric, null, null),
  (9, 'ail', 1::numeric, null, null),
  (10, 'huile-olive', 6::numeric, 'cs', null),
  (11, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'mujaddara-lentilles-boulgour-et-oignons-frits' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('biryani-de-legumes-aux-cajous', 'recette', 'Biryani de légumes aux cajous', 'vegetarien', 'riz-plat', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 20, 35, 20, true, true, null, array[]::text[], '["Rincer le riz plusieurs fois et le laisser tremper 20 min.","Faire dorer un oignon émincé 10 min dans 2 cs d’huile, réserver. Dorer les cajous 2 min.","Faire revenir le second oignon, l’ail, le gingembre, les épices et le laurier 3 min dans le reste d’huile.","Ajouter le chou-fleur en petits bouquets et la carotte en dés, cuire 5 min. Ajouter les pois chiches et les petits pois.","Ajouter le riz égoutté, 60 cl d’eau et le sel. Couvrir et cuire 15 min à feu très doux, puis 10 min hors du feu sans ouvrir.","Servir avec les oignons dorés, les cajous, les raisins, la coriandre et le yaourt au soja."]'::jsonb, 'Ne pas remuer le riz pendant la cuisson : il reste en grains séparés.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz', 300::numeric, null, null),
  (1, 'chou-fleur', 0.5::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'pois-chiches', 1::numeric, null, null),
  (5, 'oignon', 2::numeric, null, null),
  (6, 'ail', 2::numeric, null, null),
  (7, 'gingembre', 15::numeric, null, null),
  (8, 'garam-masala', 2::numeric, 'cc', null),
  (9, 'curcuma', 1::numeric, 'cc', null),
  (10, 'cardamome', 0.5::numeric, 'cc', null),
  (11, 'cannelle', 0.5::numeric, 'cc', null),
  (12, 'laurier', 2::numeric, null, null),
  (13, 'noix-cajou', 50::numeric, null, null),
  (14, 'raisins-secs', 40::numeric, null, null),
  (15, 'soja-nature', 200::numeric, null, null),
  (16, 'coriandre', 0.5::numeric, null, null),
  (17, 'huile-neutre', 4::numeric, 'cs', null),
  (18, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'biryani-de-legumes-aux-cajous' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('paella-vegetarienne-aux-haricots-et-petits-pois', 'recette', 'Paella végétarienne aux haricots et petits pois', 'vegetarien', 'riz-plat', 'riz', array['printemps', 'ete']::text[], 4, 20, 35, null, true, true, null, array[]::text[], '["Faire revenir l’oignon et l’ail 5 min dans l’huile dans une grande poêle. Ajouter les tomates râpées, le paprika et le curcuma, cuire 5 min.","Ajouter le riz et remuer 2 min.","Verser 90 cl de bouillon chaud et répartir les haricots verts. Cuire 10 min à feu moyen sans remuer.","Ajouter les haricots blancs et les petits pois, cuire encore 10 min jusqu’à absorption.","Cuire les œufs 9 min, les couper en quartiers.","Laisser reposer 5 min sous un torchon. Servir avec les œufs, le persil et le citron."]'::jsonb, 'Ne pas remuer le riz : une croûte légèrement grillée au fond (le socarrat) est recherchée.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'riz-rond', 300::numeric, null, null),
  (1, 'haricots-blancs', 1::numeric, null, null),
  (2, 'haricots-verts', 200::numeric, null, null),
  (3, 'petits-pois', 200::numeric, null, null),
  (4, 'tomate', 300::numeric, null, null),
  (5, 'oignon', 1::numeric, null, null),
  (6, 'ail', 3::numeric, null, null),
  (7, 'paprika-fume', 2::numeric, 'cc', null),
  (8, 'curcuma', 1::numeric, 'cc', null),
  (9, 'bouillon', 2::numeric, null, null),
  (10, 'citron', 1::numeric, null, null),
  (11, 'persil', 0.5::numeric, null, null),
  (12, 'oeuf', 4::numeric, null, null),
  (13, 'huile-olive', 4::numeric, 'cs', null),
  (14, 'sel', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'paella-vegetarienne-aux-haricots-et-petits-pois' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-completes-aux-choux-de-bruxelles-noix-et-parmesan', 'recette', 'Pâtes complètes aux choux de Bruxelles, noix et parmesan', 'vegetarien', 'pates', 'pâtes', array['hiver']::text[], 4, 15, 20, null, true, true, null, array[]::text[], '["Cuire les pâtes.","Couper les choux de Bruxelles en deux. Les faire dorer 10 min face coupée dans 3 cs d’huile à feu moyen, avec l’oignon rouge émincé, jusqu’à ce qu’ils soient caramélisés et tendres.","Ajouter l’ail et le piment 1 min.","Cuire les œufs mollets 6 min 30.","Mélanger les pâtes avec les choux, le parmesan, le zeste et le jus du citron, un peu d’eau de cuisson et le reste d’huile.","Servir avec les noix concassées et l’œuf mollet."]'::jsonb, 'Dorés à la poêle, les choux de Bruxelles perdent leur amertume.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates-completes', 300::numeric, null, null),
  (1, 'chou-bruxelles', 500::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'noix', 50::numeric, null, null),
  (5, 'parmesan', 60::numeric, null, null),
  (6, 'citron', 1::numeric, null, null),
  (7, 'oeuf', 4::numeric, null, null),
  (8, 'piment', 1::numeric, 'pincee', null),
  (9, 'huile-olive', 4::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-completes-aux-choux-de-bruxelles-noix-et-parmesan' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pates-aux-asperges-petits-pois-et-citron', 'recette', 'Pâtes aux asperges, petits pois et citron', 'vegetarien', 'pates', 'pâtes', array['printemps']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire les pâtes. Couper le bas des asperges et les tronçonner en biais.","Faire sauter les asperges 4 min dans 2 cs d’huile, ajouter l’ail et les petits pois 3 min.","Cuire les œufs mollets 6 min 30.","Ajouter la crème de riz, le zeste du citron, sel et poivre aux légumes.","Mélanger avec les pâtes, le parmesan, le jus du citron et un peu d’eau de cuisson.","Servir avec l’œuf mollet et la menthe."]'::jsonb, 'Plat de printemps. Hors saison, remplacer les asperges par des courgettes.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pates', 300::numeric, null, null),
  (1, 'asperge', 500::numeric, null, null),
  (2, 'petits-pois', 250::numeric, null, null),
  (3, 'ail', 2::numeric, null, null),
  (4, 'citron', 1::numeric, null, null),
  (5, 'parmesan', 60::numeric, null, null),
  (6, 'creme-riz', 100::numeric, null, null),
  (7, 'oeuf', 4::numeric, null, null),
  (8, 'menthe', 0.5::numeric, null, null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 1::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pates-aux-asperges-petits-pois-et-citron' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('wok-de-tempeh-chou-chinois-et-cajous', 'recette', 'Wok de tempeh, chou chinois et cajous', 'vegetarien', 'wok', 'riz', array['printemps', 'ete', 'automne', 'hiver']::text[], 4, 15, 15, null, true, true, null, array[]::text[], '["Cuire le riz.","Couper le tempeh en dés et le cuire 8 min à la vapeur (il perd son amertume).","Le faire dorer 5 min dans 2 cs d’huile, réserver avec les cajous dorés 2 min.","Faire sauter l’ail, le gingembre et la carotte en julienne 3 min, puis le chou émincé 2 min.","Ajouter la sauce soja, la sauce hoisin, le vinaigre, le tempeh et les cajous. Mélanger 1 min.","Finir avec l’huile de sésame et l’oignon nouveau."]'::jsonb, 'Le tempeh se remplace par du tofu ferme.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'tempeh', 400::numeric, null, null),
  (1, 'chou-chinois', 0.5::numeric, null, null),
  (2, 'carotte', 200::numeric, null, null),
  (3, 'oignon-nouveau', 3::numeric, null, null),
  (4, 'ail', 2::numeric, null, null),
  (5, 'gingembre', 15::numeric, null, null),
  (6, 'noix-cajou', 50::numeric, null, null),
  (7, 'sauce-soja', 4::numeric, 'cs', null),
  (8, 'sauce-hoisin', 2::numeric, 'cs', null),
  (9, 'vinaigre-riz', 1::numeric, 'cs', null),
  (10, 'riz', 280::numeric, null, null),
  (11, 'huile-neutre', 3::numeric, 'cs', null),
  (12, 'huile-sesame', 1::numeric, 'cs', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'wok-de-tempeh-chou-chinois-et-cajous' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)
values ('pommes-de-terre-a-la-raclette-au-four-salade-de-chou', 'recette', 'Pommes de terre à la raclette au four, salade de chou', 'vegetarien', 'gratin', 'pommes de terre', array['hiver']::text[], 4, 15, 35, null, true, true, 'grand plat à four (35 × 25 cm)', array['four']::text[], '["Préchauffer le four à 200 °C. Cuire les pommes de terre entières 20 min à l’eau salée.","Les couper en deux, les disposer dans un plat avec l’oignon rouge émincé, poivrer.","Couvrir de tranches de raclette et enfourner 12 min.","Salade : chou rouge émincé finement, pomme en bâtonnets, noix, vinaigrette moutarde.","Cuire les œufs 9 min.","Servir les pommes de terre fondantes avec la salade et les œufs."]'::jsonb, 'La raclette sans appareil. Version végétarienne : les œufs remplacent la charcuterie.', true)
on conflict (slug) do nothing;
insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)
select id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values
  (0, 'pomme-de-terre', 1000::numeric, null, null),
  (1, 'raclette', 350::numeric, null, null),
  (2, 'oignon-rouge', 1::numeric, null, null),
  (3, 'chou-rouge', 0.25::numeric, null, null),
  (4, 'pomme', 1::numeric, null, null),
  (5, 'noix', 30::numeric, null, null),
  (6, 'oeuf', 4::numeric, null, null),
  (7, 'vinaigre', 2::numeric, 'cs', null),
  (8, 'moutarde', 1::numeric, 'cc', null),
  (9, 'huile-olive', 3::numeric, 'cs', null),
  (10, 'sel', 0.5::numeric, 'cc', null),
  (11, 'poivre', 0.5::numeric, 'cc', null)
) as v(position, ingredient_id, quantity, unit, note)
where recipes.slug = 'pommes-de-terre-a-la-raclette-au-four-salade-de-chou' and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);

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

-- Nouveau contenu des fiches de départ non modifiées
update recipes set family = 'curry', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le poulet en cubes de 3 cm. Émincer finement l’oignon, hacher l’ail et râper le gingembre (une cuillère à café permet de retirer la peau facilement).","Mettre le riz à cuire : le rincer jusqu’à ce que l’eau soit claire, le couvrir de 1,5 fois son volume d’eau salée, cuire 12 min à couvert puis le laisser gonfler 5 min hors du feu.","Dans une sauteuse, faire fondre l’oignon 5 min dans l’huile à feu moyen. Ajouter l’ail, le gingembre, le curry et le curcuma et remuer 1 min : les épices doivent embaumer sans brûler.","Monter le feu, ajouter le poulet et le faire colorer 5 min en remuant.","Verser les tomates et le lait de coco, saler, porter à frémissement puis laisser mijoter 15 à 20 min à feu doux, à découvert, jusqu’à ce que la sauce nappe la cuillère.","Goûter et rectifier le sel. Servir sur le riz, parsemé de coriandre ciselée."]'::jsonb where slug = 'poulet-au-curry-et-lait-de-coco' and is_seed and steps = '["Couper le poulet en cubes. Émincer l’oignon, hacher l’ail et râper le gingembre.","Faire revenir l’oignon 5 min dans l’huile, ajouter l’ail, le gingembre, le curry et le curcuma, remuer 1 min.","Ajouter le poulet et le faire dorer 5 min.","Verser les tomates et le lait de coco, saler, puis laisser mijoter 20 min à feu doux.","Pendant ce temps, cuire le riz. Servir parsemé de coriandre."]'::jsonb;
update recipes set family = 'roti-four', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 50, rest_min = 5, lunchbox = true, reheats = true, vessel = 'grand plat à four (35 × 25 cm)', equipment = array['four']::text[], steps = '["Sortir le poulet du frigo 20 min avant. Préchauffer le four à 200 °C.","Couper les pommes de terre en quartiers (sans les éplucher si elles sont nouvelles), les carottes en tronçons de 4 cm et les oignons en quartiers.","Tout mettre dans un grand plat avec l’ail en chemise (gousses entières non épluchées), l’huile, le thym, la moitié du paprika, le sel et le poivre. Bien mélanger avec les mains.","Sécher la peau des cuisses avec du papier absorbant, les frotter avec le reste de paprika et une pincée de sel, puis les poser sur les légumes, peau vers le haut.","Enfourner 50 min en arrosant les légumes avec le jus à mi-cuisson. Le poulet est cuit quand le jus qui sort en piquant près de l’os est clair.","Laisser reposer 5 min hors du four. Presser les gousses d’ail confites sur les pommes de terre au moment de servir."]'::jsonb where slug = 'cuisses-de-poulet-roties-pommes-de-terre-et-carottes' and is_seed and steps = '["Préchauffer le four à 200 °C.","Couper les pommes de terre et les carottes en morceaux, les oignons en quartiers.","Tout mettre dans un grand plat avec l’ail en chemise, l’huile, le thym, la moitié du paprika, le sel et le poivre. Mélanger.","Poser les cuisses de poulet par-dessus, peau vers le haut, les frotter avec le reste du paprika et saler.","Enfourner 50 min, en arrosant les légumes à mi-cuisson."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 90, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre la viande dans une cocotte et la couvrir d’eau froide. Porter à ébullition, laisser bouillir 2 min, puis égoutter et rincer la viande : la sauce sera plus claire.","Remettre la viande dans la cocotte rincée, couvrir de 1,5 L d’eau froide avec le bouillon, l’oignon coupé en quatre, le laurier et le thym. Porter à frémissement.","Ajouter les carottes en rondelles épaisses et cuire 1 h 15 à couvert, à tout petit feu : l’eau doit à peine frémir.","Ajouter les champignons coupés en quartiers et cuire encore 15 min. Pendant ce temps, cuire le riz.","Prélever 40 cl de bouillon dans une casserole. Délayer la Maïzena dans la crème de riz, verser dans le bouillon en fouettant et laisser épaissir 3 min à feu doux.","Hors du feu, ajouter le jus de citron, saler et poivrer. Égoutter la viande et les légumes, les napper de sauce et servir avec le riz."]'::jsonb where slug = 'blanquette-de-veau-a-la-creme-de-riz' and is_seed and steps = '["Mettre la viande dans une cocotte, couvrir d’eau froide avec le bouillon, l’oignon coupé, le laurier et le thym. Porter à frémissement et écumer.","Ajouter les carottes en rondelles et cuire 1 h 15 à couvert, à feu doux.","Ajouter les champignons émincés et cuire encore 15 min.","Prélever 40 cl de bouillon. Délayer la Maïzena dans la crème de riz, verser dans le bouillon et épaissir 3 min.","Égoutter la viande et les légumes, napper de sauce, ajouter le jus de citron. Servir avec le riz."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 25, cook_min = 150, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array['four']::text[], steps = '["Couper la viande en cubes de 5 cm et l’éponger avec du papier absorbant. Faire dorer les lardons à sec dans une cocotte, les retirer.","Ajouter l’huile et saisir la viande à feu vif, en 2 ou 3 fois pour ne pas la faire bouillir, 4 à 5 min par fournée jusqu’à ce qu’elle soit bien brune. Remettre toute la viande et les lardons.","Saupoudrer de farine et remuer 2 min pour la cuire. Ajouter les oignons émincés, l’ail écrasé et les carottes en rondelles épaisses, cuire 3 min.","Verser le vin, 30 cl d’eau, le bouillon émietté, le thym et le laurier. Gratter le fond pour décoller les sucs. Porter à ébullition.","Couvrir et laisser mijoter 2 h 15 à feu très doux (ou au four à 150 °C). Ajouter les champignons coupés en quartiers pour les 20 dernières minutes.","Vérifier la cuisson : la viande doit se couper à la cuillère. Saler, poivrer, retirer le laurier.","Cuire les pommes de terre à la vapeur ou à l’eau salée 20 min et servir avec le bourguignon."]'::jsonb where slug = 'boeuf-bourguignon' and is_seed and steps = '["Couper la viande en gros cubes. Faire dorer les lardons dans une cocotte, les retirer.","Saisir la viande en plusieurs fois dans l’huile, puis remettre les lardons. Saupoudrer de farine et remuer 2 min.","Ajouter les oignons émincés, l’ail, les carottes en rondelles, le vin, 30 cl d’eau, le bouillon, le thym et le laurier.","Couvrir et laisser mijoter 2 h 15 à feu très doux. Ajouter les champignons pour les 20 dernières minutes.","Cuire les pommes de terre à la vapeur ou à l’eau et servir avec le bourguignon (encore meilleur réchauffé)."]'::jsonb;
update recipes set family = 'chili', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire.","Faire revenir les oignons hachés 5 min dans l’huile dans une cocotte. Ajouter l’ail, le cumin, le paprika, le piment et l’origan et remuer 1 min.","Ajouter le bœuf haché et le cuire 6 à 8 min à feu vif en l’émiettant, jusqu’à ce qu’il ne soit plus rose.","Ajouter le concentré de tomate, remuer 1 min, puis les tomates concassées et 20 cl d’eau. Saler et laisser mijoter 20 min à feu doux.","Rincer et égoutter les haricots rouges et le maïs, les ajouter et cuire encore 10 min à découvert : la sauce doit être épaisse.","Goûter, ajuster le piment et le sel. Servir avec le riz."]'::jsonb where slug = 'chili-con-carne' and is_seed and steps = '["Faire revenir les oignons émincés 5 min dans l’huile, puis l’ail.","Ajouter le bœuf et le faire dorer en l’émiettant.","Ajouter le cumin, le piment, l’origan, le concentré et les tomates. Saler et mijoter 20 min.","Ajouter les haricots rouges et le maïs égouttés, cuire encore 10 min.","Servir avec le riz."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 25, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four', 'mixeur']::text[], steps = '["Éplucher les pommes de terre, les couper en morceaux égaux et les cuire 20 min dans l’eau salée froide portée à ébullition.","Pendant ce temps, faire revenir l’oignon haché et la carotte râpée 5 min dans 1 cs d’huile. Ajouter l’ail et le bœuf, cuire 6 min en émiettant.","Ajouter le concentré de tomate et 5 cl d’eau, saler, poivrer et laisser cuire 5 min.","Préchauffer le four à 200 °C. Égoutter les pommes de terre et les écraser avec le lait chaud, 1 cs d’huile, la muscade, du sel et du poivre (pas au mixeur, la purée deviendrait collante).","Étaler la viande dans le plat, couvrir de purée, lisser et tracer des stries à la fourchette. Parsemer d’emmental.","Enfourner 25 à 30 min, jusqu’à ce que le dessus soit bien doré."]'::jsonb where slug = 'hachis-parmentier' and is_seed and steps = '["Cuire les pommes de terre épluchées 20 min à l’eau salée. Préchauffer le four à 200 °C.","Faire revenir les oignons, l’ail et la carotte râpée dans 1 cs d’huile, ajouter le bœuf et le concentré, cuire 10 min.","Écraser les pommes de terre avec le lait chaud, le reste d’huile, la muscade, le sel et le poivre.","Étaler la viande dans le plat, couvrir de purée et parsemer d’emmental.","Gratiner 25 min au four."]'::jsonb;
update recipes set family = 'lasagnes', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 30, cook_min = 45, rest_min = 10, lunchbox = true, reheats = true, vessel = 'plat à lasagnes (30 × 22 cm)', equipment = array['four']::text[], steps = '["Bolognaise : faire revenir l’oignon, la carotte en petits dés et l’ail dans 2 cs d’huile 5 min. Ajouter le bœuf et le cuire 6 min en l’émiettant.","Ajouter le coulis, l’origan, 10 cl d’eau, le sel et le poivre. Laisser mijoter 20 min à feu doux : la sauce doit rester assez liquide, les pâtes vont l’absorber.","Béchamel : chauffer 3 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait petit à petit en fouettant. Cuire 5 min jusqu’à ce qu’elle nappe. Ajouter la muscade, le sel et le poivre.","Préchauffer le four à 180 °C. Étaler un peu de bolognaise au fond du plat, puis alterner feuilles de lasagnes, bolognaise et béchamel sur 3 ou 4 couches.","Finir par une couche de béchamel, parsemer d’emmental et de parmesan.","Cuire 40 à 45 min. Laisser reposer 10 min avant de couper : les parts se tiennent mieux."]'::jsonb where slug = 'lasagnes-a-la-bolognaise' and is_seed and steps = '["Bolognaise : faire revenir oignon, ail et carotte hachés dans 1 cs d’huile, ajouter le bœuf, puis le coulis et l’origan. Mijoter 20 min.","Béchamel sans lactose : chauffer 4 cs d’huile, ajouter la farine, puis le lait petit à petit en fouettant jusqu’à épaississement. Saler, poivrer, muscader.","Préchauffer le four à 180 °C. Alterner dans le plat : bolognaise, feuilles de lasagnes, béchamel, sur 3 couches.","Finir par la béchamel, l’emmental et le parmesan.","Cuire 40 à 45 min. Laisser reposer 10 min avant de couper."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Hacher finement l’oignon, la carotte et le céleri (c’est le « soffritto », la base du goût).","Les faire revenir 8 min à feu doux dans l’huile, ajouter l’ail 1 min.","Monter le feu, ajouter le bœuf et le cuire 6 min en l’émiettant jusqu’à ce qu’il soit doré.","Ajouter le concentré de tomate, remuer 1 min, puis le coulis, l’origan et 15 cl d’eau. Saler, poivrer et laisser mijoter 25 min à feu doux, couvercle entrouvert.","Cuire les spaghetti dans une grande casserole d’eau bien salée. Garder un verre d’eau de cuisson.","Mélanger les pâtes égouttées avec la sauce et un peu d’eau de cuisson. Servir avec le parmesan."]'::jsonb where slug = 'spaghetti-bolognaise' and is_seed and steps = '["Hacher finement l’oignon, l’ail, la carotte et le céleri. Les faire revenir 8 min dans l’huile.","Ajouter le bœuf et le faire dorer.","Ajouter le coulis, le concentré, l’origan, saler et poivrer. Mijoter 25 min à couvert.","Cuire les spaghetti al dente, les mélanger à la sauce et servir avec le parmesan."]'::jsonb;
update recipes set family = 'tajine', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 20, cook_min = 50, rest_min = 30, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mélanger le poulet avec l’ail râpé, toutes les épices, 1 cs d’huile et le sel. Laisser mariner 30 min si possible.","Faire dorer le poulet 8 min dans le reste d’huile dans une cocotte ou un tajine, sur toutes les faces.","Ajouter les oignons émincés et les faire fondre 5 min.","Verser 30 cl d’eau, ajouter le citron coupé en quartiers. Couvrir et laisser mijoter 35 min à feu doux.","Ajouter les olives et cuire encore 10 min à découvert pour que la sauce réduise.","Préparer la semoule : la couvrir du même volume d’eau bouillante salée avec un filet d’huile, attendre 5 min et l’égrainer à la fourchette.","Servir le tajine parsemé de coriandre, avec la semoule."]'::jsonb where slug = 'tajine-de-poulet-aux-citrons-et-olives' and is_seed and steps = '["Faire dorer les hauts de cuisse dans 2 cs d’huile, puis les réserver.","Faire fondre les oignons émincés et l’ail, ajouter les épices.","Remettre le poulet, ajouter 30 cl d’eau, le citron en quartiers, saler. Couvrir et mijoter 40 min.","Ajouter les olives et cuire 10 min de plus à découvert.","Préparer la semoule avec le reste d’huile et servir avec la coriandre."]'::jsonb;
update recipes set family = 'couscous', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 50, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Dans un grand faitout, faire dorer le poulet 8 min dans 2 cs d’huile. Ajouter l’oignon émincé, les épices et le concentré de tomate et remuer 2 min.","Couvrir de 1,5 L d’eau, saler et porter à ébullition. Laisser cuire 20 min à couvert.","Ajouter les carottes et les navets coupés en gros tronçons, cuire 15 min.","Ajouter les courgettes en tronçons et les pois chiches égouttés, cuire encore 15 min : les légumes doivent être fondants mais entiers.","Préparer la semoule : la mélanger avec 1 cs d’huile, verser le même volume d’eau bouillante salée, couvrir 5 min et égrainer à la fourchette.","Servir la semoule avec le poulet, les légumes et beaucoup de bouillon."]'::jsonb where slug = 'couscous-au-poulet-et-aux-legumes' and is_seed and steps = '["Faire dorer le poulet dans 2 cs d’huile dans une grande cocotte, ajouter l’oignon émincé.","Ajouter les épices, le concentré et 1,2 L d’eau. Saler et cuire 15 min.","Ajouter les carottes et les navets en tronçons, cuire 20 min.","Ajouter les courgettes et les pois chiches égouttés, cuire 15 min.","Préparer la semoule avec le reste d’huile et un peu de bouillon. Servir avec le bouillon à part."]'::jsonb;
update recipes set family = 'saute', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le porc en cubes de 3 cm. Émincer les oignons, hacher l’ail et râper le gingembre. Mettre le riz à cuire.","Caramel : faire fondre la cassonade avec 3 cs d’eau dans une cocotte à feu moyen, sans remuer, jusqu’à obtenir un caramel ambré (3 à 4 min). Attention, il brûle vite.","Ajouter aussitôt le porc (ça crépite), puis les oignons, l’ail et le gingembre. Remuer pour enrober.","Verser la sauce soja, la sauce poisson et 15 cl d’eau. Couvrir et laisser mijoter 25 min à feu doux, puis 5 min à découvert pour que la sauce devienne sirupeuse.","Cuire les haricots verts 8 min à l’eau bouillante salée, puis les faire sauter 2 min dans l’huile.","Poivrer généreusement le porc et servir avec le riz et les haricots."]'::jsonb where slug = 'porc-au-caramel-et-riz' and is_seed and steps = '["Couper le porc en cubes. Faire un caramel brun avec le sucre et 2 cs d’eau dans une cocotte.","Hors du feu, ajouter 10 cl d’eau chaude (attention aux projections), puis la sauce soja et la sauce poisson.","Ajouter le porc, les oignons émincés, l’ail et le gingembre. Cuire 30 min à couvert, puis réduire à découvert.","Cuire le riz et les haricots verts. Poivrer généreusement le porc et servir."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Éplucher les pommes de terre et les cuire 20 min à l’eau salée.","Couper le filet mignon en médaillons de 2 cm, saler et poivrer. Les saisir 2 min de chaque côté dans 1 cs d’huile, les réserver.","Dans la même poêle, faire dorer l’oignon émincé et les pommes coupées en quartiers 5 min avec 1 cs d’huile et le thym.","Déglacer au vin blanc, laisser réduire 2 min, puis ajouter la crème de riz et la moutarde. Remettre la viande et cuire 8 min à feu doux : elle doit rester rosée.","Écraser les pommes de terre avec le lait chaud et le reste d’huile, saler et poivrer.","Servir les médaillons nappés de sauce, avec les pommes et la purée."]'::jsonb where slug = 'porc-aux-pommes-et-a-la-moutarde-puree' and is_seed and steps = '["Couper le filet mignon en médaillons, les dorer dans 1 cs d’huile et réserver.","Faire revenir l’oignon et les pommes en quartiers 5 min, déglacer au vin blanc.","Ajouter la crème de riz, la moutarde et le thym, remettre la viande et mijoter 15 min.","Cuire les pommes de terre et les écraser en purée avec le lait chaud et le reste d’huile. Saler et poivrer."]'::jsonb;
update recipes set family = 'mijote', starch = 'lentilles', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Rincer les lentilles. Couper les carottes en rondelles et émincer l’oignon.","Dans une cocotte, faire dorer les lardons et les saucisses piquées 8 min à sec. Retirer les saucisses.","Faire revenir l’oignon et l’ail 3 min dans le gras des lardons, ajouter les carottes et les lentilles et remuer.","Couvrir de 90 cl d’eau avec le bouillon, le laurier et le thym. Porter à ébullition puis cuire 20 min à feu doux.","Remettre les saucisses sur les lentilles et cuire encore 15 min, jusqu’à ce que les lentilles soient tendres. Ajouter un peu d’eau si elles boivent trop.","Hors du feu, ajouter la moutarde, poivrer et saler si besoin."]'::jsonb where slug = 'saucisses-aux-lentilles' and is_seed and steps = '["Faire dorer les saucisses et les lardons dans une cocotte. Réserver les saucisses.","Ajouter l’oignon émincé, l’ail et les carottes en rondelles, faire revenir 5 min.","Ajouter les lentilles rincées, le bouillon, le laurier, le thym et 3 fois leur volume d’eau.","Remettre les saucisses et cuire 35 min à couvert. Ajouter la moutarde en fin de cuisson."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Cuire les pommes de terre entières avec la peau 20 min à l’eau salée : elles doivent rester un peu fermes. Les éplucher et les couper en rondelles épaisses.","Préchauffer le four à 200 °C.","Faire dorer les lardons à sec 5 min, ajouter les oignons émincés et les faire fondre 8 min. Déglacer au vin blanc et laisser réduire 2 min.","Dans le plat, alterner pommes de terre et mélange oignons-lardons. Poivrer et verser la crème de riz.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut sur le dessus.","Enfourner 25 min, jusqu’à ce que le fromage soit fondu et doré. Servir avec une salade verte."]'::jsonb where slug = 'tartiflette' and is_seed and steps = '["Cuire les pommes de terre à l’eau 20 min, les éplucher et les couper en rondelles. Préchauffer le four à 200 °C.","Faire revenir les lardons et les oignons émincés, déglacer au vin blanc.","Dans le plat, alterner pommes de terre et lardons, verser la crème de riz et poivrer.","Couper le reblochon en deux dans l’épaisseur et le poser croûte vers le haut.","Enfourner 25 min jusqu’à ce que ce soit bien gratiné."]'::jsonb;
update recipes set family = 'gratin', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Cuire les coquillettes 2 min de moins que sur le paquet, les égoutter.","Faire sauter les champignons émincés 6 min à feu vif dans 1 cs d’huile, saler.","Béchamel : chauffer 2 cs d’huile, ajouter la farine et remuer 1 min, puis verser le lait en fouettant. Cuire 5 min jusqu’à épaississement. Ajouter la muscade, le sel, le poivre et la moitié de l’emmental.","Mélanger les pâtes, le jambon en lanières, les champignons et la béchamel.","Verser dans le plat, parsemer du reste d’emmental.","Gratiner 20 min."]'::jsonb where slug = 'gratin-de-pates-au-jambon' and is_seed and steps = '["Cuire les pâtes 2 min de moins que le temps indiqué. Préchauffer le four à 200 °C.","Faire revenir les champignons émincés dans 1 cs d’huile.","Béchamel : chauffer le reste d’huile, ajouter la farine, puis le lait en fouettant jusqu’à épaississement. Assaisonner.","Mélanger pâtes, jambon en lanières, champignons et béchamel. Verser dans le plat et couvrir d’emmental.","Gratiner 20 min."]'::jsonb;
update recipes set family = 'quiche', starch = 'pâte', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = 10, lunchbox = true, reheats = true, vessel = 'moule à tarte (28 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte, la piquer à la fourchette et la mettre 10 min au frais.","Faire dorer les lardons 5 min à sec, les égoutter sur du papier absorbant.","Battre les œufs avec le lait, la crème de riz, la muscade et le poivre (pas de sel : les lardons suffisent).","Répartir les lardons et l’emmental sur la pâte, verser l’appareil.","Cuire 35 à 40 min : la quiche est cuite quand elle est dorée et ne tremble plus au centre.","Laisser tiédir 10 min avant de démouler. Servir avec une salade verte."]'::jsonb where slug = 'quiche-lorraine-sans-creme' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer un moule avec la pâte et la piquer.","Faire dorer les lardons à sec et les répartir sur la pâte.","Battre les œufs avec le lait, la crème de riz, la muscade et le poivre (pas de sel, les lardons le sont).","Verser sur les lardons, parsemer d’emmental.","Cuire 40 min. Se mange chaud ou froid, avec une salade."]'::jsonb;
update recipes set family = 'boulettes', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mélanger le bœuf avec l’œuf, la chapelure, la moitié de l’oignon et l’ail hachés, le persil, le paprika, le cumin, le sel et le poivre. Former 20 boulettes avec les mains mouillées.","Les faire dorer 6 min dans 2 cs d’huile dans une sauteuse, en les tournant. Réserver.","Faire revenir le reste d’oignon 3 min, ajouter les tomates et 10 cl d’eau. Cuire 5 min.","Ajouter les courgettes en dés et les boulettes, couvrir et laisser mijoter 15 min.","Préparer la semoule avec le même volume d’eau bouillante salée et 1 cs d’huile, l’égrainer après 5 min.","Servir les boulettes et leur sauce sur la semoule."]'::jsonb where slug = 'boulettes-de-boeuf-a-la-tomate-et-semoule' and is_seed and steps = '["Mélanger le bœuf, l’œuf, la chapelure, la moitié du persil haché, le cumin, le paprika, le sel et le poivre. Former une vingtaine de boulettes.","Les faire dorer dans 1 cs d’huile, puis réserver.","Faire revenir l’oignon et l’ail, ajouter les courgettes en dés et les tomates. Cuire 10 min.","Remettre les boulettes dans la sauce et mijoter 15 min.","Servir avec la semoule et le reste de persil."]'::jsonb;
update recipes set family = 'wok', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire.","Sauce teriyaki : mélanger la sauce soja, le miel, l’ail et le gingembre râpés, la Maïzena et 5 cs d’eau.","Couper le poulet en morceaux et le faire dorer 6 min dans l’huile neutre à feu vif.","Verser la sauce et cuire 2 à 3 min en remuant : elle doit épaissir et laquer le poulet.","Cuire le brocoli en fleurettes 5 min à la vapeur ou à l’eau salée : il doit rester vert vif et croquant.","Servir le poulet sur le riz avec le brocoli, arroser d’huile de sésame."]'::jsonb where slug = 'poulet-teriyaki-brocoli-et-riz' and is_seed and steps = '["Préparer la sauce : sauce soja, miel, ail et gingembre râpés, Maïzena et 5 cl d’eau.","Cuire le riz. Détailler le brocoli en fleurettes et le cuire 4 min à la vapeur.","Saisir le poulet en lanières dans l’huile 6 min.","Verser la sauce et laisser napper 2 min. Ajouter le brocoli et l’huile de sésame."]'::jsonb;
update recipes set family = 'riz-saute', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Idéalement, cuire le riz la veille et le garder au frigo : du riz froid saute sans coller. Sinon, le cuire et l’étaler sur une plaque pour le refroidir 30 min.","Battre les œufs, les cuire en omelette fine dans 1 cs d’huile, la rouler et la couper en lanières.","Faire revenir l’oignon haché 3 min à feu vif dans le reste d’huile, dans un wok ou une grande poêle.","Ajouter les petits pois et le jambon en dés, sauter 3 min.","Ajouter le riz et le faire sauter 5 min à feu vif en le détachant bien.","Ajouter la sauce soja, l’omelette et le poivre, mélanger 1 min."]'::jsonb where slug = 'riz-cantonais-au-jambon-et-petits-pois' and is_seed and steps = '["Cuire le riz la veille ou 2 h avant et le laisser refroidir (il saute mieux).","Faire une omelette fine avec les œufs battus dans 1 cs d’huile, la couper en lanières.","Faire revenir l’oignon émincé, ajouter les petits pois et cuire 5 min.","Ajouter le riz et le reste d’huile, faire sauter 5 min à feu vif.","Ajouter le jambon en dés, l’omelette et la sauce soja. Poivrer."]'::jsonb;
update recipes set family = 'poelee', starch = 'pâtes', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre une grande casserole d’eau salée à bouillir pour les tagliatelles.","Couper la dinde en fines lanières, saler et poivrer. La saisir 4 min à feu vif dans 1 cs d’huile, réserver.","Faire revenir les échalotes émincées 2 min, puis les champignons en lamelles 6 min avec le reste d’huile jusqu’à ce qu’ils soient dorés.","Ajouter la crème de riz et la moutarde, laisser épaissir 3 min.","Remettre la dinde 2 min pour la réchauffer sans la durcir. Cuire les tagliatelles pendant ce temps.","Mélanger les pâtes avec la sauce et servir avec le persil."]'::jsonb where slug = 'emince-de-dinde-aux-champignons-et-tagliatelles' and is_seed and steps = '["Couper la dinde en lanières et la faire dorer dans l’huile. Réserver.","Faire revenir les échalotes et les champignons émincés 8 min.","Ajouter la crème de riz et la moutarde, remettre la dinde, assaisonner et mijoter 5 min.","Cuire les tagliatelles, mélanger à la sauce et parsemer de persil."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['printemps']::text[], prep_min = 25, cook_min = 90, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Saler l’agneau et le faire dorer 8 min dans l’huile dans une cocotte, en deux fois. Retirer l’excès de gras.","Ajouter l’oignon émincé et l’ail, cuire 3 min. Saupoudrer de farine, ajouter le concentré de tomate et remuer 1 min.","Couvrir d’eau à hauteur (environ 60 cl), ajouter le thym et le laurier. Couvrir et laisser mijoter 50 min à feu doux.","Ajouter les carottes, les navets et les pommes de terre coupés en morceaux. Cuire encore 30 min.","Ajouter les petits pois pour les 10 dernières minutes.","Goûter, poivrer et servir bien chaud."]'::jsonb where slug = 'navarin-d-agneau-printanier' and is_seed and steps = '["Faire dorer l’agneau dans l’huile, ajouter l’oignon et l’ail, saupoudrer de farine.","Ajouter le concentré, 60 cl d’eau, le thym et le laurier. Couvrir et cuire 45 min.","Ajouter les carottes, les navets et les pommes de terre en morceaux, cuire 35 min.","Ajouter les petits pois 10 min avant la fin. Rectifier l’assaisonnement."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire.","Couper le poulet en morceaux, saler et poivrer. Le faire dorer 6 min dans 1 cs d’huile, réserver.","Faire revenir l’oignon émincé 3 min, puis les champignons en lamelles et l’ail 6 min avec le reste d’huile.","Déglacer au vin blanc en grattant les sucs et laisser réduire 2 min.","Ajouter la crème de riz et le poulet, cuire 8 min à feu doux.","Servir sur le riz, parsemé de persil."]'::jsonb where slug = 'poulet-aux-champignons-et-creme-de-riz' and is_seed and steps = '["Dorer le poulet en morceaux dans l’huile, réserver.","Faire revenir l’oignon, l’ail et les champignons 8 min.","Déglacer au vin blanc, ajouter la crème de riz et le poulet. Mijoter 15 min.","Cuire le riz et servir parsemé de persil."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 20, cook_min = 60, rest_min = 30, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le porc en cubes et le mélanger avec la moitié du colombo, l’ail râpé et le jus du citron vert. Laisser 30 min si possible.","Faire dorer la viande 8 min dans l’huile dans une cocotte. Ajouter les oignons émincés et le reste de colombo, cuire 3 min.","Couvrir d’eau à hauteur, ajouter le thym et le sel. Laisser mijoter 35 min à couvert.","Ajouter les pommes de terre en cubes et cuire 15 min, puis la courgette en dés 10 min.","Cuire le riz.","Laisser réduire la sauce quelques minutes si besoin et servir avec le riz."]'::jsonb where slug = 'colombo-de-porc' and is_seed and steps = '["Mélanger le porc en cubes avec la moitié de la poudre de colombo, l’ail et le jus de citron vert (30 min si possible).","Faire revenir les oignons dans l’huile, ajouter la viande et la dorer.","Ajouter le reste de colombo, le thym et 50 cl d’eau. Cuire 30 min à couvert.","Ajouter les pommes de terre et les courgettes en morceaux, cuire 25 min. Servir avec le riz."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 20, cook_min = 75, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le chou en quartiers en retirant la partie dure du centre, le blanchir 5 min dans l’eau bouillante pour l’adoucir, puis l’égoutter.","Faire revenir les lardons et l’oignon émincé 5 min dans un grand faitout.","Ajouter le chou, les carottes en tronçons, le laurier, le thym, le bouillon et 1,5 L d’eau. Cuire 30 min à couvert.","Piquer la saucisse et l’ajouter avec les pommes de terre épluchées entières. Cuire encore 40 min à petit frémissement.","Couper la saucisse en rondelles épaisses, poivrer.","Servir les légumes et la saucisse avec un peu de bouillon."]'::jsonb where slug = 'potee-au-chou-et-saucisse-de-morteau' and is_seed and steps = '["Blanchir le chou coupé en quartiers 5 min à l’eau bouillante, égoutter.","Faire revenir les lardons et l’oignon dans une grande cocotte.","Ajouter le chou, les carottes, la saucisse piquée, le bouillon, le laurier, le thym et 1 L d’eau. Cuire 45 min à couvert.","Ajouter les pommes de terre et cuire 25 min. Couper la saucisse en rondelles pour servir."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 25, cook_min = 180, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre la viande dans un grand faitout, couvrir de 3 L d’eau froide et porter à ébullition. Écumer soigneusement la mousse qui remonte pendant 10 min.","Ajouter l’oignon coupé en deux, le bouillon, le thym, le laurier et le poivre. Laisser frémir 2 h à couvert, à tout petit feu.","Ajouter les carottes, les navets, le céleri et les poireaux ficelés, cuire 40 min.","Ajouter les pommes de terre et cuire encore 25 min. Saler en fin de cuisson.","Servir la viande tranchée et les légumes avec un peu de bouillon, la moutarde et du gros sel."]'::jsonb where slug = 'pot-au-feu' and is_seed and steps = '["Mettre la viande dans une grande marmite, couvrir d’eau froide, porter à ébullition et écumer.","Ajouter l’oignon, le bouillon, le laurier, le thym, le sel et le poivre. Cuire 2 h à petits frémissements.","Ajouter les carottes, les poireaux, les navets et le céleri en tronçons, cuire 40 min.","Ajouter les pommes de terre et cuire 25 min. Servir avec de la moutarde ; garder le bouillon pour une soupe."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 50, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire dorer le poulet 8 min dans l’huile dans une cocotte. Réserver.","Faire revenir les oignons émincés 5 min, ajouter l’ail, le paprika et le piment 1 min.","Ajouter le concentré et les tomates, puis délayer le beurre de cacahuète avec 50 cl d’eau chaude et le bouillon, et verser dans la cocotte.","Remettre le poulet, ajouter les carottes en rondelles et la patate douce en cubes. Couvrir et laisser mijoter 35 min en remuant de temps en temps (la sauce accroche).","Cuire le riz.","Goûter et saler si besoin. Servir avec le riz."]'::jsonb where slug = 'mafe-de-poulet' and is_seed and steps = '["Faire dorer le poulet dans l’huile, ajouter les oignons et l’ail.","Ajouter les tomates, le concentré, le bouillon et 50 cl d’eau. Cuire 15 min.","Délayer le beurre de cacahuète dans un peu de sauce et l’incorporer.","Ajouter la patate douce et les carottes en morceaux, le paprika et le piment. Cuire 35 min à feu doux en remuant.","Servir avec le riz."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['ete']::text[], prep_min = 20, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Saler et poivrer le poulet. Le faire dorer côté peau 6 min puis 3 min de l’autre côté dans 2 cs d’huile, dans une cocotte. Réserver.","Faire revenir l’oignon émincé et l’ail 3 min. Déglacer au vin blanc.","Ajouter les tomates en morceaux, les courgettes en rondelles et les herbes de Provence. Remettre le poulet.","Couvrir et laisser mijoter 25 min, puis ajouter les olives et cuire 10 min à découvert.","Cuire le riz.","Servir avec un filet d’huile d’olive."]'::jsonb where slug = 'poulet-a-la-provencale' and is_seed and steps = '["Dorer le poulet dans 2 cs d’huile, réserver.","Faire revenir l’oignon et l’ail, ajouter les tomates en dés et les courgettes en demi-rondelles.","Déglacer au vin blanc, remettre le poulet, ajouter les herbes. Couvrir et cuire 30 min.","Ajouter les olives 5 min avant la fin. Servir avec le riz."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 20, cook_min = 150, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array['four']::text[], steps = '["Couper le bœuf en gros cubes, l’éponger, saler et poivrer. Le saisir en plusieurs fois dans l’huile très chaude, dans une cocotte. Réserver.","Faire fondre les oignons émincés 10 min à feu moyen dans la même cocotte, jusqu’à ce qu’ils soient dorés.","Remettre la viande, saupoudrer de farine et remuer 2 min.","Verser la bière, ajouter la cassonade, le vinaigre, le thym et le laurier. Étaler la moutarde sur le dessus (elle remplace le pain d’épices traditionnel).","Couvrir et laisser mijoter 2 h 30 à feu très doux, en remuant de temps en temps.","Cuire les pommes de terre à l’eau ou en frites au four, et servir avec la carbonade."]'::jsonb where slug = 'carbonade-flamande' and is_seed and steps = '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, saupoudrer de farine et de cassonade.","Remettre la viande, verser la bière, le vinaigre, ajouter thym et laurier.","Tartiner la moutarde à la surface, couvrir et mijoter 2 h 30 à feu très doux.","Servir avec des pommes de terre vapeur."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['ete']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les pâtes dans une grande casserole d’eau salée. Garder un verre d’eau de cuisson.","Couper le poulet en lanières, saler et poivrer. Le faire dorer 6 min dans l’huile.","Ajouter la courgette en demi-rondelles et cuire 4 min.","Ajouter les tomates cerises coupées en deux, cuire 2 min : elles doivent juste éclater.","Hors du feu, ajouter les pâtes, le pesto et 3 à 4 cs d’eau de cuisson pour rendre la sauce onctueuse.","Servir avec le parmesan."]'::jsonb where slug = 'pates-au-poulet-pesto-et-tomates-cerises' and is_seed and steps = '["Cuire les pâtes al dente.","Faire dorer le poulet en dés et les courgettes en petits dés dans l’huile 8 min.","Ajouter les tomates cerises coupées en deux, cuire 2 min.","Mélanger avec les pâtes et le pesto, parsemer de parmesan."]'::jsonb;
update recipes set family = 'gratin', starch = 'riz', seasons = array['ete']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 190 °C. Cuire le riz.","Couper les courgettes en rondelles, les faire revenir 8 min dans 1 cs d’huile pour qu’elles rendent leur eau. Saler.","Faire revenir l’oignon et l’ail hachés dans le reste d’huile, ajouter le bœuf et cuire 6 min en émiettant.","Ajouter les tomates et les herbes, cuire 10 min. Saler et poivrer.","Alterner courgettes et viande dans le plat, parsemer d’emmental.","Gratiner 25 min. Servir avec le riz."]'::jsonb where slug = 'gratin-de-courgettes-au-boeuf-hache' and is_seed and steps = '["Couper les courgettes en rondelles et les faire revenir 10 min dans 1 cs d’huile. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates et les herbes, cuire 10 min.","Alterner courgettes et viande dans le plat, couvrir d’emmental.","Gratiner 25 min. Servir avec le riz."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['ete']::text[], prep_min = 30, cook_min = 50, rest_min = 15, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 22 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Couper les aubergines en tranches de 1 cm, les badigeonner de 4 cs d’huile, saler et les rôtir 20 min sur des plaques.","Cuire les pommes de terre en rondelles 10 min à l’eau salée.","Faire revenir l’oignon et l’ail dans 1 cs d’huile, ajouter le bœuf 6 min, puis les tomates, le paprika et la cannelle. Laisser mijoter 15 min.","Béchamel : 1 cs d’huile, la farine, puis le lait en fouettant. Cuire 5 min, laisser tiédir et ajouter l’œuf battu, le sel et le poivre.","Baisser le four à 180 °C. Monter : pommes de terre, la moitié des aubergines, la viande, le reste des aubergines, puis la béchamel et le parmesan.","Cuire 40 min. Laisser reposer 15 min avant de couper."]'::jsonb where slug = 'moussaka-sans-lactose' and is_seed and steps = '["Couper les aubergines et les pommes de terre en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Faire revenir l’oignon, l’ail et le bœuf, ajouter les tomates, le paprika et la cannelle, cuire 15 min.","Béchamel : 3 cs d’huile, la farine puis le lait. Hors du feu, ajouter l’œuf battu.","Monter : pommes de terre, aubergines, viande, aubergines, béchamel, parmesan.","Cuire 30 min à 180 °C. Laisser reposer 10 min."]'::jsonb;
update recipes set family = 'roti-four', starch = 'boulgour', seasons = array['printemps', 'ete']::text[], prep_min = 15, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = 'grand plat à four (35 × 25 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Mélanger le poulet avec le zeste et le jus d’un citron, l’ail écrasé, le thym, 2 cs d’huile, le sel et le poivre.","Couper les courgettes en tronçons et les oignons rouges en quartiers, les disposer dans un plat avec le reste d’huile.","Poser le poulet dessus, peau vers le haut, avec le second citron en rondelles. Enfourner 40 min.","Pendant ce temps, cuire le boulgour 12 min dans 1,5 fois son volume d’eau avec le bouillon, puis le laisser gonfler 5 min.","Mélanger le boulgour avec un peu de jus de cuisson du plat.","Servir le poulet et les légumes sur le boulgour."]'::jsonb where slug = 'poulet-au-citron-et-au-thym-boulgour' and is_seed and steps = '["Préchauffer le four à 200 °C. Mélanger le poulet avec le jus d’un citron, l’ail écrasé, le thym, 2 cs d’huile, sel et poivre.","Disposer dans un plat avec les courgettes en morceaux, les oignons en quartiers et le second citron en rondelles.","Rôtir 40 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon, 12 min. Servir avec le jus de cuisson."]'::jsonb;
update recipes set family = 'mijote', starch = 'polenta', seasons = array['automne', 'hiver']::text[], prep_min = 10, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Piquer les saucisses et les faire dorer 8 min dans 1 cs d’huile. Les couper en tronçons.","Faire revenir l’oignon et l’ail dans la même poêle 3 min, ajouter les tomates et les herbes. Remettre les saucisses et laisser mijoter 15 min.","Cuire les haricots verts 8 min à l’eau salée.","Polenta : porter 1 L d’eau salée à ébullition, verser la polenta en pluie en fouettant et cuire 5 min en remuant. Ajouter le parmesan et le reste d’huile.","Servir la polenta crémeuse avec les saucisses à la tomate et les haricots."]'::jsonb where slug = 'saucisses-a-la-tomate-et-polenta' and is_seed and steps = '["Dorer les saucisses coupées en tronçons dans 1 cs d’huile.","Ajouter l’oignon et l’ail, puis les tomates et les herbes. Mijoter 20 min.","Cuire les haricots verts à la vapeur.","Cuire la polenta dans 1 L d’eau salée en remuant 5 min, ajouter le reste d’huile et le parmesan."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper la dinde en cubes et la patate douce en dés de 2 cm.","Faire dorer la dinde 5 min dans 1 cs d’huile, réserver.","Faire revenir l’oignon et l’ail 4 min dans le reste d’huile, ajouter le curry et le garam masala 1 min.","Ajouter la patate douce, le lait de coco et 10 cl d’eau, saler. Cuire 15 min à couvert.","Remettre la dinde et cuire 5 min, puis ajouter les épinards jusqu’à ce qu’ils tombent.","Cuire le riz et servir."]'::jsonb where slug = 'dinde-au-curry-et-patate-douce' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les épices.","Ajouter la dinde en cubes et la dorer 5 min.","Ajouter la patate douce en dés, le lait de coco et 10 cl d’eau. Saler et cuire 20 min.","Ajouter les épinards 2 min avant la fin. Servir avec le riz."]'::jsonb;
update recipes set family = 'wok', starch = 'nouilles', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 15, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les nouilles selon le paquet, les rincer à l’eau froide et les égoutter.","Mélanger la sauce soja, le miel et 2 cs d’eau.","Faire chauffer le wok à feu très vif avec 1 cs d’huile. Saisir le bœuf 2 min en une seule couche, réserver.","Faire sauter l’oignon, l’ail et le gingembre 1 min, puis les légumes surgelés 5 min avec le reste d’huile.","Ajouter les nouilles, la sauce et le bœuf, mélanger 2 min.","Finir avec l’huile de sésame."]'::jsonb where slug = 'wok-de-boeuf-aux-legumes-et-nouilles' and is_seed and steps = '["Cuire les nouilles selon le paquet, les égoutter et les huiler légèrement.","Saisir le bœuf 2 min à feu très vif dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, le gingembre et les légumes 6 min.","Ajouter les nouilles, le bœuf, la sauce soja et le miel. Sauter 2 min et finir avec l’huile de sésame."]'::jsonb;
update recipes set family = 'mijote', starch = 'haricots', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 45, rest_min = null, lunchbox = true, reheats = true, vessel = 'cocotte allant au four', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Réchauffer les cuisses de canard 10 min à la poêle pour faire fondre leur graisse.","Faire dorer les saucisses coupées en tronçons 6 min dans 1 cs de graisse de canard.","Faire revenir l’oignon, la carotte en dés et l’ail 5 min. Ajouter les tomates, le paprika, le thym, le laurier et 20 cl d’eau.","Ajouter les haricots égouttés, les saucisses et le canard désossé en morceaux. Mélanger et verser dans un plat.","Parsemer de chapelure et cuire 30 min au four, en enfonçant la croûte une fois à mi-cuisson.","Poivrer et servir bien chaud."]'::jsonb where slug = 'cassoulet-express' and is_seed and steps = '["Préchauffer le four à 180 °C. Dorer les saucisses en tronçons et les cuisses de canard dans leur graisse.","Faire revenir l’oignon, l’ail et les carottes en dés dans la même cocotte.","Ajouter les haricots égouttés, les tomates, le paprika, le thym, le laurier et 20 cl d’eau. Remettre les viandes (canard effiloché).","Saupoudrer de chapelure et enfourner 35 min."]'::jsonb;
update recipes set family = 'gratin', starch = 'patate douce', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Cuire les patates douces et les pommes de terre en morceaux 20 min à l’eau salée. Les écraser avec le lait chaud, la muscade, sel et poivre.","Préchauffer le four à 200 °C.","Faire revenir l’oignon et l’ail dans l’huile, ajouter le poulet coupé en petits dés et cuire 6 min.","Ajouter les épinards décongelés et bien pressés, saler et poivrer.","Étaler le poulet aux épinards dans le plat, couvrir de purée et d’emmental.","Gratiner 25 min."]'::jsonb where slug = 'parmentier-de-patate-douce-au-poulet' and is_seed and steps = '["Cuire les patates douces et les pommes de terre en morceaux 20 min à l’eau. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail et le poulet en petits dés, ajouter les épinards et cuire 5 min.","Écraser les légumes avec le lait, l’huile, la muscade, le sel et le poivre.","Mettre le poulet dans le plat, couvrir de purée et d’emmental. Gratiner 20 min."]'::jsonb;
update recipes set family = 'poelee', starch = 'gnocchis', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Retirer la peau des saucisses et émietter la chair.","La faire dorer 6 min dans 1 cs d’huile à feu moyen-vif, réserver.","Dans la même poêle, faire dorer les gnocchis 6 à 8 min avec le reste d’huile, sans les cuire à l’eau avant : ils deviennent croustillants dehors et fondants dedans.","Ajouter l’ail et les tomates cerises coupées en deux, cuire 2 min.","Ajouter les épinards et la saucisse, mélanger jusqu’à ce que les épinards tombent.","Poivrer et servir avec le parmesan."]'::jsonb where slug = 'gnocchis-poeles-saucisse-et-epinards' and is_seed and steps = '["Retirer la peau des saucisses et faire dorer la chair émiettée dans une grande poêle.","Ajouter l’huile et les gnocchis, les faire dorer 8 min en remuant.","Ajouter l’ail, les tomates cerises et les épinards, cuire 3 min jusqu’à ce que les épinards tombent.","Poivrer et parsemer de parmesan."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les pâtes dans l’eau bouillante salée. Garder un verre d’eau de cuisson.","Couper le chorizo en petits dés et le faire revenir à sec 3 min : il rend une huile parfumée.","Ajouter l’oignon émincé et l’ail, cuire 3 min dans cette huile.","Ajouter les tomates, saler légèrement et laisser mijoter 10 min.","Ajouter les épinards, puis les pâtes et un peu d’eau de cuisson. Mélanger 1 min.","Servir avec le parmesan."]'::jsonb where slug = 'pates-au-chorizo-et-a-la-tomate' and is_seed and steps = '["Faire revenir le chorizo en rondelles à sec 3 min, puis l’oignon et l’ail dans l’huile.","Ajouter les tomates et mijoter 12 min.","Ajouter les épinards et les laisser tomber 2 min.","Mélanger avec les pâtes cuites al dente et parsemer de parmesan."]'::jsonb;
update recipes set family = 'riz-plat', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le poulet en morceaux et le chorizo en rondelles. Les faire dorer 8 min dans l’huile dans une grande sauteuse, réserver.","Faire revenir l’oignon et l’ail 4 min dans la graisse rendue, ajouter le paprika et le riz, remuer 2 min pour l’enrober.","Ajouter les tomates, 50 cl d’eau chaude avec le bouillon, puis remettre le poulet et le chorizo.","Couvrir et cuire 18 min à feu doux sans remuer.","Ajouter les petits pois, couvrir et cuire encore 5 min.","Servir avec des quartiers de citron."]'::jsonb where slug = 'riz-au-poulet-et-chorizo' and is_seed and steps = '["Dorer le poulet en morceaux dans l’huile, puis le chorizo en rondelles. Réserver.","Faire revenir l’oignon et l’ail, ajouter le paprika, le riz et les tomates.","Verser 70 cl de bouillon chaud, remettre le poulet et le chorizo, cuire 18 min à couvert.","Ajouter les petits pois, cuire 5 min et servir avec le citron."]'::jsonb;
update recipes set family = 'mijote', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 120, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper le bœuf en cubes de 3 cm. Le saisir en plusieurs fois dans l’huile très chaude, réserver.","Faire fondre les oignons émincés 10 min à feu moyen. Ajouter l’ail, le cumin et le concentré de tomate.","Hors du feu (le paprika brûle facilement), ajouter le paprika et mélanger, puis remettre aussitôt la viande.","Ajouter les tomates, le bouillon, le laurier et 50 cl d’eau. Couvrir et laisser mijoter 1 h 15 à feu doux.","Ajouter les carottes en rondelles et les pommes de terre en cubes, cuire encore 40 min.","Rectifier l’assaisonnement et servir."]'::jsonb where slug = 'goulash-de-boeuf' and is_seed and steps = '["Saisir la viande en cubes dans l’huile, en plusieurs fois. Réserver.","Faire fondre les oignons émincés 10 min, ajouter l’ail, le paprika et le cumin, remuer 1 min sans laisser brûler.","Remettre la viande, ajouter le concentré, les tomates, le bouillon, le laurier et 60 cl d’eau. Couvrir et mijoter 1 h 15.","Ajouter les carottes et les pommes de terre en morceaux, cuire 40 min. Encore meilleur réchauffé."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Saler le poulet et le faire dorer 8 min dans l’huile dans une cocotte. Réserver.","Faire fondre les oignons émincés 8 min, ajouter l’ail.","Hors du feu, ajouter le paprika et remuer 30 s, puis ajouter les tomates et 20 cl d’eau avec le bouillon.","Remettre le poulet, couvrir et laisser mijoter 25 min.","Ajouter la crème de riz et cuire 5 min à découvert. Cuire le riz pendant ce temps.","Servir parsemé de persil."]'::jsonb where slug = 'poulet-au-paprika-et-creme-de-riz' and is_seed and steps = '["Dorer le poulet dans l’huile, réserver.","Faire revenir les oignons 8 min, ajouter l’ail et le paprika.","Ajouter les tomates, le bouillon et 20 cl d’eau, remettre le poulet. Couvrir et cuire 25 min.","Ajouter la crème de riz, réduire 5 min. Servir avec le riz et le persil."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire décongeler les crevettes dans une passoire sous un filet d’eau froide, puis les éponger. Mettre le riz à cuire.","Faire fondre l’oignon émincé 5 min dans l’huile, ajouter l’ail, le gingembre râpé et le curry, remuer 1 min.","Ajouter les tomates et le lait de coco, saler et laisser mijoter 10 min à découvert : la sauce doit épaissir.","Ajouter les épinards, puis les crevettes : 2 min suffisent pour les réchauffer (déjà cuites, elles durcissent si elles cuisent plus).","Ajouter le jus du citron vert et goûter.","Servir sur le riz, parsemé de coriandre."]'::jsonb where slug = 'curry-de-crevettes-au-lait-de-coco' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter le curry.","Ajouter les tomates et le lait de coco, saler et mijoter 10 min.","Ajouter les crevettes décongelées et les épinards, chauffer 4 min (pas plus, elles durciraient).","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Cuire les pommes de terre épluchées en morceaux 20 min à l’eau salée.","Pendant ce temps, faire fondre les poireaux émincés 10 min à couvert dans 1 cs d’huile avec une pincée de sel.","Pocher le colin 5 min dans l’eau frémissante salée (il peut être encore surgelé), l’égoutter et l’effeuiller en retirant les arêtes éventuelles. Arroser du jus de citron.","Préchauffer le four à 200 °C. Écraser les pommes de terre avec le lait chaud, 2 cs d’huile, la muscade, sel et poivre.","Dans le plat, étaler les poireaux, puis le poisson, puis la purée. Parsemer d’emmental.","Gratiner 20 à 25 min."]'::jsonb where slug = 'parmentier-de-colin' and is_seed and steps = '["Cuire les pommes de terre 20 min à l’eau salée. Pocher le colin 8 min dans le lait frémissant, l’égoutter en gardant le lait.","Faire fondre les poireaux émincés dans 1 cs d’huile 10 min.","Écraser les pommes de terre avec le lait de cuisson, le reste d’huile, la muscade, le sel et le poivre.","Émietter le poisson avec le jus de citron, le mélanger aux poireaux et étaler dans le plat. Couvrir de purée et d’emmental.","Gratiner 20 min à 200 °C."]'::jsonb;
update recipes set family = 'roti-four', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'grande plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile, l’ail écrasé, les herbes, le sel et le poivre.","Les rôtir 25 min sur une plaque.","Cuire les haricots verts 6 min à l’eau bouillante salée et les égoutter.","Ajouter les haricots sur la plaque, poser les pavés de saumon, les saupoudrer de paprika et les arroser du reste d’huile. Ajouter des rondelles de citron.","Cuire encore 12 à 15 min : le saumon doit rester nacré au centre.","Servir avec un filet de jus de citron."]'::jsonb where slug = 'saumon-au-four-pommes-de-terre-et-haricots-verts' and is_seed and steps = '["Préchauffer le four à 200 °C. Couper les pommes de terre en quartiers, les mélanger avec 2 cs d’huile, le paprika, les herbes et le sel.","Rôtir 20 min.","Ajouter les haricots verts, les pavés de saumon, l’ail et les rondelles de citron, arroser du reste d’huile.","Cuire encore 15 min. Poivrer au moment de servir."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les pâtes dans une grande casserole d’eau salée.","Faire revenir l’oignon émincé 4 min dans l’huile, ajouter l’ail 1 min.","Ajouter les tomates et l’origan, laisser mijoter 12 min.","Ajouter le thon égoutté émietté et les olives, réchauffer 2 min sans trop remuer pour garder des morceaux.","Mélanger avec les pâtes égouttées et un peu d’eau de cuisson.","Servir avec le parmesan et du poivre."]'::jsonb where slug = 'pates-au-thon-et-a-la-tomate' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile.","Ajouter les tomates et l’origan, mijoter 15 min.","Ajouter le thon émietté et les olives, chauffer 2 min.","Mélanger avec les pâtes cuites al dente et servir avec le parmesan."]'::jsonb;
update recipes set family = 'quiche', starch = 'pâte', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = 10, lunchbox = true, reheats = true, vessel = 'moule à tarte (28 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte et la piquer.","Étaler la moutarde au fond de la pâte : elle l’imperméabilise et parfume la quiche.","Répartir le thon émietté, puis les tomates en rondelles épépinées.","Battre les œufs avec le lait, la crème de riz, le sel et le poivre, verser sur la garniture.","Parsemer d’emmental et cuire 35 à 40 min.","Laisser tiédir 10 min. Servir avec une salade verte."]'::jsonb where slug = 'quiche-thon-tomate-et-moutarde' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer le moule, piquer la pâte et la badigeonner de moutarde.","Répartir le thon émietté.","Battre les œufs avec le lait, la crème de riz, le sel et le poivre, verser sur le thon.","Disposer les rondelles de tomate et l’emmental. Cuire 40 min."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['ete']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire.","Faire revenir l’oignon et l’ail 4 min dans 2 cs d’huile dans une sauteuse.","Ajouter les tomates en dés, la courgette en demi-rondelles et les herbes. Saler et cuire 15 min.","Ajouter les olives, poser le colin sur les légumes, saler et poivrer.","Couvrir et cuire 8 à 10 min à feu doux : le poisson doit s’effeuiller facilement.","Arroser du reste d’huile, parsemer de basilic et servir avec le riz."]'::jsonb where slug = 'colin-a-la-provencale-et-riz' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates et les courgettes en dés et les herbes. Cuire 15 min.","Poser les filets de colin sur la sauce, saler, couvrir et cuire 8 min.","Ajouter les olives et le basilic.","Servir avec le riz."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire. Couper les carottes en fines rondelles.","Faire revenir l’oignon, l’ail et le gingembre râpé 4 min dans l’huile, ajouter le curcuma.","Ajouter les carottes, le lait de coco et 10 cl d’eau, saler. Cuire 10 min.","Poser le cabillaud en gros morceaux dans la sauce, couvrir et cuire 7 min à feu doux sans remuer.","Ajouter le jus du citron vert.","Servir sur le riz avec la coriandre."]'::jsonb where slug = 'cabillaud-au-lait-de-coco-et-gingembre' and is_seed and steps = '["Faire revenir l’oignon, l’ail, le gingembre râpé et les carottes en fins bâtonnets 5 min.","Ajouter le curcuma et le lait de coco, saler et porter à frémissement.","Déposer le cabillaud en gros morceaux, couvrir et cuire 8 min.","Ajouter le jus de citron vert et la coriandre. Servir avec le riz."]'::jsonb;
update recipes set family = 'riz-plat', starch = 'riz', seasons = array['ete']::text[], prep_min = 20, cook_min = 35, rest_min = 5, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon et l’ail hachés 4 min dans l’huile dans une grande poêle.","Ajouter les tomates en dés, le paprika et le curcuma, cuire 3 min.","Ajouter le riz et remuer 2 min pour bien l’enrober.","Verser 80 cl de bouillon chaud et cuire 12 min à feu moyen, sans remuer.","Répartir le colin en morceaux, les crevettes et les petits pois, enfoncer légèrement. Couvrir et cuire encore 8 min.","Laisser reposer 5 min sous un torchon, servir avec des quartiers de citron."]'::jsonb where slug = 'paella-express-aux-crevettes-et-colin' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter les tomates en dés et cuire 5 min.","Ajouter le riz, le paprika et le curcuma, remuer 2 min, puis verser 80 cl de bouillon chaud.","Cuire 15 min sans remuer. Ajouter le colin en morceaux et les petits pois, cuire 8 min.","Ajouter les crevettes, couvrir et laisser reposer 5 min. Servir avec des quartiers de citron."]'::jsonb;
update recipes set family = 'tajine', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Chermoula : mélanger l’ail râpé, le cumin, le paprika, le curcuma, la moitié de la coriandre hachée, le jus d’½ citron, 2 cs d’huile et le sel. Y enrober le poisson.","Couper les pommes de terre en rondelles fines, les carottes en rondelles, les tomates en tranches.","Huiler le fond d’une cocotte ou d’un tajine, étaler les pommes de terre et les carottes, puis les tomates.","Ajouter 15 cl d’eau, couvrir et cuire 20 min à feu doux.","Poser le poisson, les olives et le reste du citron en rondelles. Couvrir et cuire encore 12 min.","Parsemer du reste de coriandre et servir avec le pain, pour la sauce."]'::jsonb where slug = 'tajine-de-poisson-aux-pommes-de-terre' and is_seed and steps = '["Préparer la marinade : coriandre hachée, ail, cumin, paprika, curcuma, jus de citron, huile et sel. Y enrober le poisson.","Disposer dans une cocotte les pommes de terre en rondelles, les carottes, puis les tomates.","Ajouter 15 cl d’eau, couvrir et cuire 20 min.","Poser le poisson et les olives dessus, napper du reste de marinade, cuire 12 min à couvert."]'::jsonb;
update recipes set family = 'wok', starch = 'nouilles', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Sauce : mélanger la sauce soja, le miel, le gingembre et l’ail râpés et 3 cs d’eau.","Cuire les nouilles selon le paquet, les rincer à l’eau froide.","Cuire les pavés de saumon 4 min côté peau dans 1 cs d’huile, puis 2 min de l’autre côté.","Verser la moitié de la sauce et laisser réduire 1 min en arrosant le saumon : il devient laqué.","Dans un wok, faire sauter les légumes 5 min avec le reste d’huile, ajouter les nouilles et le reste de sauce 2 min.","Servir les nouilles avec le saumon, arrosé d’huile de sésame."]'::jsonb where slug = 'saumon-teriyaki-et-nouilles-sautees' and is_seed and steps = '["Mélanger sauce soja, miel, gingembre et ail râpés.","Cuire le saumon en cubes 4 min dans 1 cs d’huile, ajouter la moitié de la sauce et laquer 1 min. Réserver.","Cuire les nouilles. Faire sauter les légumes 6 min dans le reste d’huile.","Ajouter les nouilles et le reste de sauce, puis le saumon et l’huile de sésame."]'::jsonb;
update recipes set family = 'lasagnes', starch = 'pâtes', seasons = array['automne', 'hiver']::text[], prep_min = 25, cook_min = 40, rest_min = 10, lunchbox = true, reheats = true, vessel = 'plat à lasagnes (30 × 22 cm)', equipment = array['four']::text[], steps = '["Faire décongeler les épinards dans une casserole avec l’ail haché 8 min, puis les presser fortement.","Béchamel : chauffer 3 cs d’huile, ajouter la farine 1 min, puis le lait en fouettant. Cuire 5 min, assaisonner avec la muscade, le sel et le poivre.","Couper le saumon cru en petits cubes.","Préchauffer le four à 180 °C. Huiler le plat, alterner feuilles de lasagnes, épinards, saumon et béchamel sur 3 couches.","Finir par la béchamel et l’emmental.","Cuire 40 min. Laisser reposer 10 min."]'::jsonb where slug = 'lasagnes-saumon-et-epinards' and is_seed and steps = '["Faire dégeler et égoutter les épinards, les faire revenir avec l’ail. Couper le saumon en dés.","Béchamel : chauffer l’huile, ajouter la farine, puis le lait en fouettant. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, saumon et béchamel sur 3 couches.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Cuire les pommes de terre en rondelles 12 min à l’eau salée.","Faire fondre les poireaux émincés 10 min dans l’huile, à couvert, avec une pincée de sel.","Sauce : délayer la Maïzena dans le lait froid, ajouter la crème de riz, chauffer en remuant jusqu’à épaississement. Saler et poivrer.","Dans le plat, étaler les pommes de terre, les poireaux, puis le cabillaud en gros morceaux.","Napper de sauce et parsemer de comté.","Gratiner 20 min."]'::jsonb where slug = 'gratin-de-poisson-aux-poireaux' and is_seed and steps = '["Cuire les pommes de terre en rondelles 10 min à l’eau. Préchauffer le four à 200 °C.","Faire fondre les poireaux émincés dans l’huile 10 min.","Délayer la Maïzena dans le lait, ajouter la crème de riz et faire épaissir 2 min. Assaisonner.","Dans le plat : pommes de terre, poireaux, poisson en morceaux, puis la sauce et le comté.","Cuire 25 min."]'::jsonb;
update recipes set family = 'galettes', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 25, rest_min = 15, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les pommes de terre épluchées 20 min à l’eau salée, les écraser et laisser tiédir.","Mélanger avec le thon égoutté, les œufs, l’oignon râpé, le persil, le zeste du citron, le paprika, le sel et le poivre.","Former 12 galettes de 2 cm d’épaisseur et les passer dans la chapelure. Les mettre 15 min au frais pour qu’elles se tiennent.","Cuire les haricots verts 8 min à l’eau salée.","Dorer les galettes 4 min de chaque côté dans l’huile à feu moyen.","Servir avec les haricots et des quartiers de citron."]'::jsonb where slug = 'galettes-de-thon-et-pommes-de-terre' and is_seed and steps = '["Cuire les pommes de terre 20 min à l’eau et les écraser.","Mélanger avec le thon, les œufs, l’oignon et le persil hachés, le zeste du citron, le paprika, le sel et le poivre.","Former 12 galettes et les passer dans la chapelure.","Les dorer 3 min par face dans l’huile. Servir avec les haricots verts et le citron. Se réchauffent au four ou à la poêle."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 15, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les spaghetti dans l’eau salée. Garder un verre d’eau de cuisson.","Faire dorer la chapelure 2 min à sec dans une poêle, réserver.","Faire revenir l’ail émincé et le piment 1 min dans l’huile des sardines et l’huile d’olive.","Ajouter les tomates cerises coupées en deux, cuire 3 min.","Ajouter les sardines en morceaux (arêtes comprises, elles sont fondantes), le zeste et le jus du citron.","Mélanger avec les pâtes et un peu d’eau de cuisson. Parsemer de persil et de chapelure dorée."]'::jsonb where slug = 'spaghetti-aux-sardines-et-citron' and is_seed and steps = '["Dorer la chapelure à sec dans une poêle, réserver.","Cuire les spaghetti.","Faire revenir l’ail et le piment dans l’huile, ajouter les tomates cerises puis les sardines émiettées.","Mélanger avec les pâtes, le zeste et le jus du citron et le persil. Parsemer de chapelure dorée."]'::jsonb;
update recipes set family = 'riz-saute', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire le riz la veille si possible, ou l’étaler pour le refroidir : un riz froid saute sans coller.","Battre les œufs et les cuire en omelette fine dans 1 cs d’huile, couper en lanières.","Faire chauffer le reste d’huile à feu vif dans un wok, faire sauter l’oignon, l’ail et la carotte en petits dés 3 min.","Ajouter les petits pois et les crevettes 2 min.","Ajouter le riz et le faire sauter 5 min en le détachant.","Ajouter la sauce soja, l’omelette et l’huile de sésame, mélanger 1 min."]'::jsonb where slug = 'riz-frit-aux-crevettes' and is_seed and steps = '["Cuire le riz à l’avance et le laisser refroidir.","Brouiller les œufs dans 1 cs d’huile, réserver.","Faire sauter l’oignon, l’ail, les carottes en petits dés et les petits pois 6 min.","Ajouter le riz et le reste d’huile, sauter 4 min, puis les crevettes, les œufs, la sauce soja et l’huile de sésame."]'::jsonb;
update recipes set family = 'soupe', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir le poireau émincé et la carotte en dés 5 min dans l’huile.","Ajouter les pommes de terre en petits cubes, le thym, le paprika, le bouillon et 70 cl d’eau. Cuire 15 min.","Écraser une partie des pommes de terre dans la casserole pour épaissir.","Ajouter le lait, le maïs égoutté et le colin en morceaux. Cuire 6 min à frémissement, sans bouillir.","Saler et poivrer.","Servir dans des bols avec la ciboulette et le pain grillé."]'::jsonb where slug = 'chaudree-de-poisson-au-mais' and is_seed and steps = '["Faire revenir le poireau et la carotte en dés dans l’huile 5 min.","Ajouter les pommes de terre en cubes, le bouillon, le paprika, le thym et 50 cl d’eau. Cuire 15 min.","Ajouter le lait, le maïs égoutté et le colin en morceaux. Cuire 8 min à frémissement.","Écraser grossièrement quelques pommes de terre pour épaissir, ajouter la ciboulette. Se transporte bien en bocal ou en thermos."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 15, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les tagliatelles dans l’eau salée.","Couper le saumon en cubes, les saisir 2 min dans l’huile, réserver.","Faire suer l’échalote émincée 2 min, ajouter les épinards 1 min.","Ajouter la crème de riz, le zeste du citron, sel et poivre. Chauffer 2 min.","Remettre le saumon, ajouter les pâtes et un filet de jus de citron.","Servir avec la ciboulette."]'::jsonb where slug = 'pates-au-saumon-et-creme-de-riz' and is_seed and steps = '["Cuire les tagliatelles.","Faire revenir l’échalote dans l’huile, ajouter le saumon en dés et le cuire 3 min.","Ajouter la crème de riz, le zeste du citron et les épinards. Chauffer 2 min.","Mélanger avec les pâtes, ajouter un filet de jus de citron et la ciboulette."]'::jsonb;
update recipes set family = 'roti-four', starch = 'boulgour', seasons = array['ete']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = 'plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau avec le bouillon.","Couper la courgette en fines rondelles et les tomates cerises en deux.","Sur 4 feuilles de papier cuisson, disposer les légumes, un pavé de saumon, des rondelles de citron, sel, poivre et un filet d’huile. Fermer hermétiquement.","Cuire 15 min.","Mélanger le boulgour avec le basilic et le reste d’huile, servir avec les papillotes ouvertes à table."]'::jsonb where slug = 'saumon-en-papillote-et-boulgour-aux-legumes' and is_seed and steps = '["Préchauffer le four à 200 °C.","Répartir les courgettes en fins rubans et les tomates cerises sur 4 feuilles de papier cuisson, poser les pavés, ajouter citron, huile, sel et poivre. Fermer.","Cuire 20 min.","Cuire le boulgour dans 2 fois son volume d’eau avec le bouillon. Servir avec le basilic."]'::jsonb;
update recipes set family = 'mijote', starch = 'légumineuses', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon et l’ail 4 min dans l’huile dans une sauteuse.","Ajouter le cumin et le paprika 30 s, puis les tomates et les pois chiches égouttés. Saler et cuire 12 min.","Ajouter les épinards jusqu’à ce qu’ils tombent.","Poser le cabillaud dans la sauce, saler et poivrer, couvrir et cuire 8 min à feu doux.","Arroser du jus de citron.","Servir avec le pain, pour saucer."]'::jsonb where slug = 'cabillaud-a-la-tomate-et-aux-pois-chiches' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les tomates et les pois chiches égouttés, mijoter 12 min.","Ajouter les épinards, puis poser le cabillaud en morceaux. Couvrir et cuire 8 min.","Arroser de jus de citron."]'::jsonb;
update recipes set family = 'gratin', starch = 'riz', seasons = array['ete']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 190 °C. Cuire le riz.","Couper les courgettes en rondelles et les faire revenir 10 min dans l’huile avec l’ail, pour qu’elles rendent leur eau. Saler.","Battre les œufs avec la crème de riz, les herbes, le sel et le poivre.","Mélanger les courgettes et le thon émietté dans le plat, verser l’appareil.","Parsemer d’emmental et cuire 25 min.","Servir avec le riz."]'::jsonb where slug = 'gratin-de-courgettes-au-thon' and is_seed and steps = '["Faire revenir les courgettes en rondelles avec l’ail dans l’huile 10 min. Préchauffer le four à 180 °C.","Battre les œufs avec la crème de riz, la moitié de l’emmental, les herbes, le sel et le poivre.","Mélanger courgettes et thon émietté dans le plat, verser l’appareil et le reste d’emmental.","Cuire 30 min. Servir avec le riz."]'::jsonb;
update recipes set family = 'boulettes', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 25, rest_min = 15, lunchbox = true, reheats = true, vessel = null, equipment = array['mixeur']::text[], steps = '["Mixer brièvement le colin décongelé et bien égoutté avec l’œuf, l’ail, le persil, le zeste du citron, le sel et le poivre. Ajouter la chapelure.","Former 20 boulettes avec les mains mouillées et les mettre 15 min au frais.","Les dorer 5 min dans 2 cs d’huile en les tournant délicatement.","Ajouter le coulis, le cumin et 10 cl d’eau, couvrir et cuire 10 min.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir avec le jus du citron."]'::jsonb where slug = 'boulettes-de-poisson-sauce-tomate-et-semoule' and is_seed and steps = '["Mixer le colin décongelé et bien égoutté avec l’œuf, la chapelure, la moitié du persil, l’ail, le zeste du citron, le sel et le poivre.","Former des boulettes et les dorer dans 2 cs d’huile.","Ajouter le coulis et le cumin, mijoter 15 min.","Préparer la semoule avec le reste d’huile, servir avec le persil et un trait de citron."]'::jsonb;
update recipes set family = 'couscous', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon émincé 4 min dans 2 cs d’huile dans un faitout. Ajouter le concentré, le ras el hanout et le paprika.","Ajouter les carottes et le navet en tronçons et 1,2 L d’eau salée. Cuire 20 min.","Ajouter les courgettes et les pois chiches, cuire 10 min.","Ajouter le poisson en gros morceaux et cuire 6 min à frémissement.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir avec le bouillon et la coriandre."]'::jsonb where slug = 'couscous-de-poisson' and is_seed and steps = '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1 L d’eau. Saler.","Ajouter les carottes et les navets, cuire 15 min, puis les courgettes et les pois chiches, 10 min.","Déposer le poisson en gros morceaux dans le bouillon et cuire 8 min à frémissement.","Préparer la semoule avec le reste d’huile, servir avec la coriandre."]'::jsonb;
update recipes set family = 'wok', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 15, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire le riz.","Sauce : sauce soja, miel, jus du citron vert et 2 cs d’eau.","Faire chauffer le wok à feu vif avec l’huile, faire sauter l’ail et le gingembre 30 s.","Ajouter les légumes et les faire sauter 5 min : ils doivent rester croquants.","Ajouter les crevettes et la sauce, mélanger 2 min.","Servir sur le riz avec les cacahuètes concassées."]'::jsonb where slug = 'wok-de-crevettes-aux-legumes-et-riz' and is_seed and steps = '["Cuire le riz.","Faire sauter l’ail, le gingembre et les légumes 6 min à feu vif.","Ajouter les crevettes, la sauce soja et le miel, sauter 2 min.","Ajouter le jus de citron vert et les cacahuètes concassées."]'::jsonb;
update recipes set family = 'bol', starch = 'boulgour', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Couper le saumon en cubes, le saisir 3 min dans 1 cs d’huile, arroser de sauce soja.","Faire revenir les pois chiches égouttés 4 min avec l’ail haché dans 1 cs d’huile.","Vinaigrette : jus et zeste du citron, reste d’huile, sel et poivre.","Mélanger le boulgour avec la vinaigrette et les épinards crus.","Composer les bols : boulgour, pois chiches, saumon."]'::jsonb where slug = 'bol-de-boulgour-au-saumon-epinards-et-citron' and is_seed and steps = '["Cuire le boulgour 12 min dans 2 fois son volume d’eau salée.","Cuire le saumon 4 min par face dans 1 cs d’huile, l’effeuiller.","Faire tomber les épinards avec l’ail 2 min, ajouter les pois chiches.","Mélanger le tout avec le jus du citron, la sauce soja et le reste d’huile. Se mange chaud ou froid."]'::jsonb;
update recipes set family = 'roti-four', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = 'grande plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 210 °C. Couper les pommes de terre en quartiers et l’oignon rouge en lamelles.","Les mélanger avec 3 cs d’huile, l’ail écrasé, la moitié du paprika et le sel. Rôtir 25 min.","Saupoudrer le cabillaud du reste de paprika et l’arroser du reste d’huile.","Le poser sur les pommes de terre avec les tomates cerises, cuire 12 min.","Arroser du jus de citron et parsemer de persil."]'::jsonb where slug = 'cabillaud-au-paprika-fume-et-pommes-de-terre-roties' and is_seed and steps = '["Préchauffer le four à 200 °C. Mélanger les pommes de terre en quartiers et l’oignon avec 3 cs d’huile, la moitié du paprika et le sel.","Rôtir 25 min.","Ajouter les tomates cerises et le cabillaud, badigeonné du reste d’huile, de l’ail écrasé et du reste de paprika.","Cuire 12 à 15 min. Servir avec le citron et le persil."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire. Faire décongeler les épinards 5 min dans une casserole et les égoutter.","Faire fondre l’oignon émincé 5 min dans l’huile. Ajouter l’ail, le gingembre râpé, le curry et le garam masala, remuer 1 min.","Ajouter les tomates et le lait de coco, saler, et laisser mijoter 10 min à découvert.","Ajouter les pois chiches égouttés et rincés et les épinards, cuire encore 10 min : la sauce doit napper.","Écraser quelques pois chiches à la fourchette dans la sauce pour l’épaissir.","Goûter et servir avec le riz."]'::jsonb where slug = 'curry-de-pois-chiches-et-epinards' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter les tomates, le lait de coco et les épinards. Saler et cuire 10 min.","Ajouter les pois chiches égouttés et mijoter 10 min.","Servir avec le riz."]'::jsonb;
update recipes set family = 'dahl', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Rincer les lentilles corail jusqu’à ce que l’eau soit presque claire. Mettre le riz à cuire.","Faire revenir l’oignon 5 min dans l’huile, ajouter l’ail, le gingembre et les épices, remuer 1 min.","Ajouter les lentilles, les tomates, le lait de coco et 50 cl d’eau. Saler.","Cuire 20 min à feu doux en remuant souvent : les lentilles doivent se défaire en purée.","Ajouter les épinards et le jus du citron, mélanger jusqu’à ce qu’ils tombent.","Servir avec le riz."]'::jsonb where slug = 'dahl-de-lentilles-corail' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile avec les épices.","Ajouter les lentilles rincées, les tomates, le lait de coco et 50 cl d’eau. Saler.","Cuire 20 min en remuant, jusqu’à ce que les lentilles soient fondantes.","Ajouter les épinards et le jus de citron. Servir avec le riz."]'::jsonb;
update recipes set family = 'chili', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Mettre le riz à cuire. Râper la carotte.","Faire revenir les oignons et l’ail 5 min dans l’huile, ajouter la carotte 3 min.","Ajouter les épices et remuer 1 min, puis les lentilles rincées, les tomates et 50 cl d’eau.","Cuire 25 min à feu doux : les lentilles doivent être tendres.","Ajouter les haricots rouges et le maïs égouttés, saler et cuire 10 min à découvert.","Goûter, ajuster le piment et servir avec le riz."]'::jsonb where slug = 'chili-sin-carne' and is_seed and steps = '["Faire revenir les oignons, l’ail et la carotte râpée dans l’huile.","Ajouter les épices, les lentilles rincées, les tomates et 50 cl d’eau. Cuire 25 min.","Ajouter les haricots rouges et le maïs égouttés, cuire 10 min.","Servir avec le riz."]'::jsonb;
update recipes set family = 'lasagnes', starch = 'pâtes', seasons = array['ete']::text[], prep_min = 30, cook_min = 45, rest_min = 10, lunchbox = true, reheats = true, vessel = 'plat à lasagnes (30 × 22 cm)', equipment = array['four']::text[], steps = '["Couper courgettes et aubergines en petits dés. Les faire revenir 15 min dans 2 cs d’huile avec l’oignon et l’ail, à feu moyen, jusqu’à ce qu’ils soient tendres. Ajouter le coulis, saler et cuire 5 min.","Béchamel : chauffer 4 cs d’huile, ajouter la farine 1 min, verser le lait en fouettant. Cuire 5 min, saler et poivrer.","Préchauffer le four à 180 °C.","Alterner lasagnes, légumes et béchamel sur 3 couches, en commençant par un peu de légumes.","Finir par la béchamel, la mozzarella en morceaux et le parmesan. Cuire 40 min.","Laisser reposer 10 min et parsemer de basilic."]'::jsonb where slug = 'lasagnes-aux-legumes-du-soleil' and is_seed and steps = '["Faire revenir l’oignon, l’ail, les courgettes et les aubergines en dés dans 2 cs d’huile 15 min. Ajouter le coulis.","Béchamel : 4 cs d’huile, la farine, puis le lait en fouettant. Assaisonner.","Préchauffer le four à 180 °C. Alterner lasagnes, légumes et béchamel sur 3 couches.","Finir par la béchamel, la mozzarella et le parmesan. Cuire 40 min. Ajouter le basilic."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['hiver']::text[], prep_min = 20, cook_min = 60, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 160 °C. Éplucher les pommes de terre et les couper en rondelles de 3 mm, sans les rincer (l’amidon lie le gratin).","Les cuire 10 min dans le lait avec 1 gousse d’ail écrasée, la muscade, le sel et le poivre, en remuant délicatement.","Frotter le plat avec la 2e gousse d’ail. Verser les pommes de terre et leur lait, ajouter la crème de riz et le comté.","Cuire 50 min : le dessus doit être doré et une lame doit s’enfoncer sans résistance.","Cuire les lentilles 25 min dans 3 fois leur volume d’eau, saler à la fin et égoutter.","Assaisonner les lentilles tièdes avec l’échalote hachée, la moutarde, le vinaigre et l’huile."]'::jsonb where slug = 'gratin-dauphinois-et-salade-de-lentilles' and is_seed and steps = '["Préchauffer le four à 160 °C. Couper les pommes de terre en fines rondelles.","Les cuire 10 min dans le lait avec l’ail, la muscade, le sel et le poivre.","Verser dans le plat frotté d’ail, ajouter la crème de riz et le comté. Cuire 50 min.","Cuire les lentilles 25 min, les assaisonner avec l’échalote, la moutarde, le vinaigre et l’huile."]'::jsonb;
update recipes set family = 'quiche', starch = 'pâte', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 40, rest_min = 10, lunchbox = true, reheats = true, vessel = 'moule à tarte (28 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte, la piquer et la précuire 10 min.","Faire fondre les poireaux émincés 12 min dans l’huile, à couvert, avec une pincée de sel : ils doivent être tendres et sans coloration.","Battre les œufs avec le lait, la crème de riz, la muscade, le sel et le poivre.","Étaler les poireaux sur la pâte, verser l’appareil.","Disposer les rondelles de chèvre et cuire 35 à 40 min.","Laisser tiédir 10 min. Servir avec une salade."]'::jsonb where slug = 'quiche-aux-poireaux-et-au-chevre' and is_seed and steps = '["Préchauffer le four à 180 °C. Foncer le moule avec la pâte.","Faire fondre les poireaux émincés dans l’huile 12 min.","Battre les œufs avec le lait, la crème de riz, la muscade, le sel et le poivre.","Étaler les poireaux sur la pâte, verser l’appareil et disposer les rondelles de chèvre. Cuire 40 min."]'::jsonb;
update recipes set family = 'soupe', starch = 'pâtes', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper tous les légumes en petits dés de taille égale.","Faire revenir le poireau, le céleri, les carottes et l’ail 5 min dans l’huile.","Ajouter les tomates, le bouillon et 1,5 L d’eau. Cuire 15 min.","Ajouter les courgettes, les haricots blancs rincés et les pâtes. Cuire 12 min.","Goûter et saler.","Servir chaque bol avec une cuillère de pesto et du parmesan."]'::jsonb where slug = 'minestrone' and is_seed and steps = '["Faire revenir le poireau, le céleri, les carottes et l’ail dans l’huile 5 min.","Ajouter les tomates, le bouillon et 1,2 L d’eau. Cuire 15 min.","Ajouter les courgettes, les haricots blancs et les pâtes, cuire 12 min.","Servir avec une cuillère de pesto et du parmesan."]'::jsonb;
update recipes set family = 'soupe', starch = 'lentilles', seasons = array['automne', 'hiver']::text[], prep_min = 10, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array['mixeur']::text[], steps = '["Faire revenir l’oignon et l’ail 4 min dans l’huile avec le cumin et le paprika.","Ajouter les carottes en rondelles, les lentilles rincées, le bouillon et 1,2 L d’eau.","Cuire 20 min : lentilles et carottes doivent être très tendres.","Mixer avec le lait de coco jusqu’à ce que ce soit lisse. Saler.","Ajouter le jus du citron.","Servir avec la coriandre et le pain grillé."]'::jsonb where slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile avec le cumin et le paprika.","Ajouter les carottes en rondelles, les lentilles, le bouillon et 1,2 L d’eau. Cuire 20 min.","Mixer avec le lait de coco et le jus de citron.","Servir avec la coriandre. Se transporte en thermos."]'::jsonb;
update recipes set family = 'mijote', starch = 'semoule', seasons = array['ete']::text[], prep_min = 25, cook_min = 45, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper courgettes et aubergines en dés de 2 cm, les tomates en quartiers et les oignons en lamelles.","Faire dorer les aubergines 8 min dans 2 cs d’huile, réserver. Faire de même avec les courgettes 5 min.","Faire fondre les oignons et l’ail 5 min dans 1 cs d’huile, ajouter les tomates et les herbes, cuire 10 min.","Remettre aubergines et courgettes, saler, poivrer et mijoter 20 min à couvert.","Creuser 4 puits, y casser les œufs, couvrir et cuire 6 min.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile."]'::jsonb where slug = 'ratatouille-oeufs-et-semoule' and is_seed and steps = '["Couper tous les légumes en dés.","Faire revenir les aubergines dans 3 cs d’huile 10 min, ajouter oignons, ail et courgettes, puis tomates et herbes.","Saler, couvrir et mijoter 30 min.","Creuser 4 puits, y casser les œufs, couvrir et cuire 8 min. Servir avec la semoule."]'::jsonb;
update recipes set family = 'gratin', starch = 'lentilles', seasons = array['ete']::text[], prep_min = 30, cook_min = 50, rest_min = 15, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 22 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Couper les aubergines en tranches, les badigeonner de 4 cs d’huile, saler et rôtir 20 min.","Faire revenir l’oignon et l’ail dans 1 cs d’huile, ajouter les lentilles rincées, les tomates, la cannelle et 40 cl d’eau. Cuire 25 min.","Béchamel : 1 cs d’huile, la farine, puis le lait en fouettant. Cuire 5 min, laisser tiédir, ajouter l’œuf battu, sel et poivre.","Baisser le four à 180 °C. Alterner aubergines et lentilles dans le plat.","Couvrir de béchamel et de feta émiettée. Cuire 35 min.","Laisser reposer 15 min avant de couper."]'::jsonb where slug = 'moussaka-vegetarienne-aux-lentilles' and is_seed and steps = '["Couper les aubergines en tranches, les badigeonner de 3 cs d’huile et les rôtir 20 min à 200 °C.","Cuire les lentilles 20 min. Faire revenir l’oignon et l’ail, ajouter tomates, lentilles et cannelle, cuire 10 min.","Béchamel : 3 cs d’huile, la farine, puis le lait. Hors du feu, ajouter l’œuf.","Monter : aubergines, lentilles, aubergines, béchamel et feta émiettée. Cuire 30 min à 180 °C."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['ete']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper les aubergines en cubes de 2 cm. Les faire dorer 12 min dans 3 cs d’huile à feu moyen, en remuant. Saler.","Réserver la moitié des aubergines. Ajouter l’ail et le piment au reste, puis les tomates. Cuire 12 min.","Cuire les pâtes.","Mélanger pâtes, sauce et aubergines réservées.","Ajouter la mozzarella en morceaux et le basilic, mélanger hors du feu.","Servir avec le parmesan et un filet d’huile."]'::jsonb where slug = 'pates-alla-norma-aubergines-tomate-mozzarella' and is_seed and steps = '["Couper les aubergines en dés et les faire dorer 15 min dans 3 cs d’huile.","Ajouter l’ail, le piment et les tomates, saler et mijoter 15 min.","Cuire les pâtes al dente et les mélanger à la sauce.","Ajouter la mozzarella en dés, le basilic et le parmesan."]'::jsonb;
update recipes set family = 'gratin', starch = 'gnocchis', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 10, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C.","Faire revenir l’ail 1 min dans l’huile, ajouter le coulis et l’origan, saler et cuire 5 min.","Ajouter les épinards et les gnocchis crus, mélanger.","Verser dans un plat, couvrir de mozzarella en morceaux et de parmesan.","Cuire 20 min : les gnocchis cuisent dans la sauce et le fromage gratine."]'::jsonb where slug = 'gnocchis-gratines-tomate-mozzarella' and is_seed and steps = '["Préchauffer le four à 200 °C.","Faire revenir l’ail dans l’huile, ajouter le coulis et l’origan, cuire 5 min.","Mélanger la sauce avec les gnocchis crus et les épinards dans le plat.","Couvrir de mozzarella et de parmesan, cuire 20 min."]'::jsonb;
update recipes set family = 'omelette', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Éplucher les pommes de terre, les couper en fines lamelles. Émincer les oignons.","Les cuire doucement 20 min dans 5 cs d’huile, à feu moyen-doux, à couvert : elles doivent confire sans dorer. Saler.","Battre les œufs avec le paprika, le sel et le poivre. Ajouter les pommes de terre égouttées et laisser reposer 5 min.","Chauffer le reste d’huile dans une poêle de 24 cm, verser le mélange et cuire 6 min à feu doux.","Retourner la tortilla à l’aide d’une assiette et cuire encore 4 min.","Cuire les haricots verts 8 min à l’eau salée. Servir la tortilla en parts, tiède ou froide."]'::jsonb where slug = 'tortilla-de-patatas' and is_seed and steps = '["Couper les pommes de terre en fines lamelles et les oignons en fines tranches.","Les cuire 20 min à feu doux dans l’huile, sans les dorer. Égoutter.","Battre les œufs avec le paprika, saler, poivrer, ajouter les pommes de terre et laisser reposer 5 min.","Cuire dans une poêle huilée 8 min, retourner avec une assiette et cuire 4 min.","Servir avec les haricots verts. Excellente froide en boîte à lunch."]'::jsonb;
update recipes set family = 'omelette', starch = 'boulgour', seasons = array['ete']::text[], prep_min = 15, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = 'moule à manqué (24 cm)', equipment = array['four']::text[], steps = '["Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Couper les courgettes en fines rondelles, l’oignon rouge en lamelles. Les faire revenir 8 min dans 2 cs d’huile, dans une poêle allant au four.","Battre les œufs avec la menthe ciselée, sel et poivre. Verser sur les légumes, parsemer de feta.","Cuire 8 min à feu doux, couvert.","Finir 5 min sous le gril du four.","Servir avec le boulgour mélangé aux tomates en dés et au reste d’huile."]'::jsonb where slug = 'frittata-de-courgettes-a-la-feta-et-boulgour' and is_seed and steps = '["Préchauffer le four à 180 °C. Faire revenir l’oignon et les courgettes en dés dans 2 cs d’huile 10 min.","Battre les œufs avec la menthe, le sel et le poivre, ajouter les légumes et la feta émiettée.","Verser dans un moule huilé et cuire 20 min au four.","Cuire le boulgour et le mélanger avec les tomates en dés et le reste d’huile."]'::jsonb;
update recipes set family = 'couscous', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 45, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon émincé 4 min dans 2 cs d’huile, ajouter le concentré et les épices.","Ajouter les carottes et les navets en tronçons, 1,5 L d’eau et le sel. Cuire 20 min.","Ajouter la courge en cubes, les courgettes et les pois chiches, cuire 15 min.","Faire gonfler les raisins secs 5 min dans un peu de bouillon.","Préparer la semoule avec le même volume d’eau bouillante salée et le reste d’huile.","Servir la semoule avec les légumes, le bouillon et les raisins."]'::jsonb where slug = 'couscous-aux-legumes-et-pois-chiches' and is_seed and steps = '["Faire revenir l’oignon dans 2 cs d’huile, ajouter les épices, le concentré et 1,2 L d’eau. Saler.","Ajouter les carottes, les navets et la courge en morceaux, cuire 25 min.","Ajouter les courgettes, les pois chiches et les raisins, cuire 15 min.","Préparer la semoule avec le reste d’huile. Servir le bouillon à part."]'::jsonb;
update recipes set family = 'tajine', starch = 'semoule', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire fondre les oignons émincés 6 min dans l’huile. Ajouter l’ail et les épices, remuer 1 min.","Ajouter les carottes en rondelles et la patate douce en cubes, mélanger.","Ajouter les abricots coupés en deux, le miel, les pois chiches et 40 cl d’eau. Saler.","Couvrir et cuire 25 min à feu doux : les légumes doivent être fondants.","Préparer la semoule.","Servir parsemé de coriandre."]'::jsonb where slug = 'tajine-de-legumes-aux-abricots' and is_seed and steps = '["Faire revenir les oignons et l’ail dans 2 cs d’huile avec les épices.","Ajouter la patate douce et les carottes en morceaux, 40 cl d’eau, saler. Cuire 20 min à couvert.","Ajouter les pois chiches, les abricots coupés et le miel. Cuire 15 min.","Servir avec la semoule et la coriandre."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Cuire le chou-fleur en bouquets et les pommes de terre en rondelles 10 min à l’eau salée. Bien égoutter.","Béchamel : chauffer l’huile, ajouter la farine 1 min, puis le lait en fouettant. Cuire 5 min.","Hors du feu, ajouter les œufs battus, la moitié du comté, la muscade, sel et poivre.","Disposer les légumes dans le plat, napper de sauce.","Parsemer du reste de comté et gratiner 25 min."]'::jsonb where slug = 'gratin-de-chou-fleur-et-pommes-de-terre' and is_seed and steps = '["Cuire le chou-fleur en fleurettes et les pommes de terre en morceaux 12 min à la vapeur. Préchauffer le four à 200 °C.","Béchamel : huile et farine, puis le lait en fouettant. Hors du feu, ajouter les œufs et la moitié du comté.","Mettre les légumes dans le plat, napper de béchamel et couvrir du reste de comté.","Gratiner 25 min."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['ete']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Couper les pommes de terre en petits dés et les haricots verts en tronçons.","Mettre les pommes de terre dans l’eau bouillante salée, ajouter les pâtes 2 min plus tard, puis les haricots verts 6 min avant la fin.","Garder un verre d’eau de cuisson et égoutter le tout.","Mélanger avec le pesto et un peu d’eau de cuisson pour une sauce onctueuse.","Ajouter les tomates cerises coupées en deux et le parmesan.","Arroser d’un filet d’huile."]'::jsonb where slug = 'pates-au-pesto-haricots-verts-et-pommes-de-terre' and is_seed and steps = '["Cuire les pommes de terre en petits dés 5 min dans une grande casserole d’eau salée.","Ajouter les pâtes et les haricots verts, et cuire le temps indiqué sur le paquet.","Égoutter en gardant une louche d’eau, mélanger avec le pesto, l’huile et un peu d’eau.","Ajouter les tomates cerises et le parmesan."]'::jsonb;
update recipes set family = 'boulettes', starch = 'semoule', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 25, cook_min = 25, rest_min = 20, lunchbox = true, reheats = true, vessel = 'plaque de four', equipment = array['four', 'mixeur']::text[], steps = '["Mixer grossièrement les pois chiches bien égouttés et séchés avec l’oignon, l’ail, le persil, la coriandre, les épices, la farine et le sel : la pâte doit rester granuleuse.","Former 20 boulettes un peu aplaties et les mettre 20 min au frais.","Préchauffer le four à 200 °C. Les poser sur une plaque, les badigeonner de 3 cs d’huile.","Cuire 25 min en les retournant à mi-cuisson.","Préparer la semoule avec le même volume d’eau bouillante salée, ajouter le jus du citron, le reste d’huile et les herbes restantes.","Servir avec les tomates en dés."]'::jsonb where slug = 'falafels-au-four-et-semoule-aux-herbes' and is_seed and steps = '["Préchauffer le four à 200 °C. Mixer les pois chiches égouttés avec l’oignon, l’ail, les herbes, le cumin, le paprika, la farine et le sel.","Former des boulettes, les huiler (2 cs) et les cuire 25 min en les retournant à mi-cuisson.","Préparer la semoule, ajouter les tomates en dés, le jus du citron et le reste d’huile.","Servir les falafels sur la semoule."]'::jsonb;
update recipes set family = 'wok', starch = 'nouilles', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 15, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Presser le tofu 10 min entre deux torchons, puis le couper en cubes.","Cuire les nouilles, les rincer à l’eau froide.","Sauce : sauce soja, miel, Maïzena et 5 cs d’eau.","Dorer le tofu 8 min dans 2 cs d’huile, réserver.","Faire sauter l’ail, le gingembre, la carotte et le brocoli 5 min dans le reste d’huile.","Ajouter les nouilles, le tofu et la sauce, mélanger 2 min. Servir avec les cacahuètes et l’huile de sésame."]'::jsonb where slug = 'wok-de-tofu-brocoli-et-nouilles' and is_seed and steps = '["Couper le tofu en cubes, l’enrober de Maïzena et le dorer dans 2 cs d’huile. Réserver.","Cuire les nouilles.","Faire sauter l’ail, le gingembre, le brocoli en fleurettes et les carottes 6 min.","Ajouter les nouilles, le tofu, la sauce soja, le miel, puis l’huile de sésame et les cacahuètes."]'::jsonb;
update recipes set family = 'riz-saute', starch = 'riz', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire le riz la veille ou l’étaler pour le refroidir.","Couper le tofu pressé en dés, le dorer 8 min dans 2 cs d’huile avec le cinq-épices et 1 cs de sauce soja. Réserver.","Brouiller les œufs dans la poêle, réserver.","Faire sauter l’oignon et la carotte en dés 4 min dans le reste d’huile, ajouter les petits pois 2 min.","Ajouter le riz et le faire sauter 5 min à feu vif.","Ajouter le tofu, les œufs et le reste de sauce soja."]'::jsonb where slug = 'riz-saute-au-tofu-et-legumes' and is_seed and steps = '["Cuire le riz à l’avance et le laisser refroidir.","Dorer le tofu en dés avec le cinq-épices dans 1 cs d’huile.","Faire sauter l’oignon, les carottes et les petits pois, puis le riz avec le reste d’huile.","Ajouter les œufs battus, remuer jusqu’à ce qu’ils prennent, puis le tofu et la sauce soja."]'::jsonb;
update recipes set family = 'gratin', starch = 'pommes de terre', seasons = array['automne', 'hiver']::text[], prep_min = 25, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Cuire les pommes de terre 20 min à l’eau salée.","Faire revenir l’oignon, l’ail, la carotte râpée et les champignons hachés 8 min dans 2 cs d’huile.","Ajouter les lentilles rincées, le concentré, le thym et 60 cl d’eau. Cuire 25 min, saler.","Préchauffer le four à 200 °C. Écraser les pommes de terre avec le lait chaud et le reste d’huile.","Étaler les lentilles dans le plat, couvrir de purée et d’emmental.","Gratiner 25 min."]'::jsonb where slug = 'parmentier-vegetarien-aux-lentilles' and is_seed and steps = '["Cuire les lentilles 25 min et les pommes de terre 20 min. Préchauffer le four à 200 °C.","Faire revenir l’oignon, l’ail, les carottes râpées et les champignons hachés dans 1 cs d’huile.","Ajouter les lentilles, le concentré et le thym, cuire 5 min.","Écraser les pommes de terre avec le lait et le reste d’huile. Monter le parmentier, couvrir d’emmental et gratiner 20 min."]'::jsonb;
update recipes set family = 'pates', starch = 'pâtes', seasons = array['automne', 'hiver']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Cuire les tagliatelles.","Faire dorer les champignons émincés 8 min à feu vif dans l’huile, sans couvrir, en une seule couche si possible.","Ajouter les échalotes et l’ail 2 min.","Ajouter la crème de riz, saler et poivrer, cuire 3 min.","Mélanger avec les pâtes et un peu d’eau de cuisson.","Servir avec le parmesan et le persil."]'::jsonb where slug = 'pates-aux-champignons-et-creme-de-riz' and is_seed and steps = '["Faire dorer les champignons émincés dans l’huile à feu vif, ajouter échalotes et ail.","Ajouter la crème de riz, saler, poivrer et réduire 3 min.","Mélanger avec les tagliatelles cuites, le parmesan et le persil."]'::jsonb;
update recipes set family = 'poelee', starch = 'polenta', seasons = array['automne']::text[], prep_min = 10, cook_min = 20, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire dorer les champignons en quartiers 8 min à feu vif dans 2 cs d’huile, ajouter l’ail, le thym et le persil. Saler.","Cuire les œufs mollets 6 min 30, les refroidir et les écaler.","Polenta : porter le lait et 50 cl d’eau salée à ébullition, verser la polenta en pluie en fouettant, cuire 5 min.","Ajouter le parmesan et le reste d’huile à la polenta.","Servir la polenta avec les champignons et un œuf mollet."]'::jsonb where slug = 'polenta-cremeuse-et-poelee-de-champignons' and is_seed and steps = '["Faire dorer les champignons avec l’ail et le thym dans 2 cs d’huile.","Porter le lait et 50 cl d’eau à ébullition, verser la polenta en pluie et cuire 5 min en remuant.","Ajouter le parmesan et le reste d’huile.","Cuire les œufs 6 min (mollets). Servir polenta, champignons, œuf et persil."]'::jsonb;
update recipes set family = 'roti-four', starch = 'boulgour', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 210 °C.","Couper le chou-fleur en bouquets et l’oignon rouge en quartiers. Les mélanger avec les pois chiches, 3 cs d’huile, les épices et le sel.","Rôtir 30 min en remuant à mi-cuisson : le chou-fleur doit être doré sur les bords.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Mélanger le boulgour avec le jus du citron, le persil et le reste d’huile.","Servir les légumes sur le boulgour avec la feta émiettée."]'::jsonb where slug = 'chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour' and is_seed and steps = '["Préchauffer le four à 210 °C. Mélanger le chou-fleur en fleurettes, les pois chiches, l’oignon et les épices avec 3 cs d’huile.","Rôtir 30 min sur une plaque.","Cuire le boulgour, l’assaisonner avec le jus du citron et le reste d’huile.","Servir avec le persil et la feta émiettée."]'::jsonb;
update recipes set family = 'mijote', starch = 'lentilles', seasons = array['hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon, le céleri, les carottes en rondelles et l’ail 5 min dans l’huile.","Ajouter les lentilles rincées, les tomates, le laurier, le thym, le bouillon et 1 L d’eau.","Cuire 30 min à feu doux.","Cuire les œufs mollets 6 min 30.","Saler et poivrer les lentilles, ajouter la moutarde.","Servir avec l’œuf coupé en deux."]'::jsonb where slug = 'lentilles-mijotees-aux-carottes' and is_seed and steps = '["Faire revenir l’oignon, l’ail, le céleri et les carottes dans l’huile.","Ajouter les lentilles, les tomates, le bouillon, le laurier, le thym et 80 cl d’eau. Cuire 30 min.","Cuire les œufs durs 10 min.","Ajouter la moutarde aux lentilles et servir avec les œufs coupés en deux."]'::jsonb;
update recipes set family = 'lasagnes', starch = 'pâtes', seasons = array['hiver']::text[], prep_min = 25, cook_min = 40, rest_min = 10, lunchbox = true, reheats = true, vessel = 'plat à lasagnes (30 × 22 cm)', equipment = array['four']::text[], steps = '["Faire décongeler les épinards avec l’ail 8 min, les presser fortement.","Béchamel : 4 cs d’huile, la farine 1 min, puis le lait en fouettant. Cuire 5 min avec la muscade, sel et poivre.","Mélanger la moitié de la béchamel avec les épinards.","Préchauffer le four à 180 °C. Huiler le plat, alterner lasagnes, épinards et rondelles de chèvre sur 3 couches.","Couvrir du reste de béchamel et d’emmental.","Cuire 40 min, laisser reposer 10 min."]'::jsonb where slug = 'lasagnes-epinards-et-chevre' and is_seed and steps = '["Faire revenir les épinards dégelés et égouttés avec l’ail dans 1 cs d’huile.","Béchamel : 4 cs d’huile, la farine, puis le lait. Assaisonner avec muscade, sel et poivre.","Préchauffer le four à 180 °C. Alterner lasagnes, épinards, chèvre émietté et béchamel.","Finir par la béchamel et l’emmental. Cuire 40 min."]'::jsonb;
update recipes set family = 'quiche', starch = 'pâte', seasons = array['ete']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'moule à tarte (28 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 200 °C. Foncer le moule avec la pâte et la piquer.","Étaler la moutarde au fond et parsemer de comté.","Couper les tomates en rondelles, les disposer en rosace, saler, poivrer, parsemer d’herbes et arroser d’1 cs d’huile.","Cuire 35 min.","Cuire les lentilles 25 min, les assaisonner avec l’échalote, le vinaigre et le reste d’huile.","Servir la tarte tiède avec la salade de lentilles."]'::jsonb where slug = 'tarte-a-la-tomate-moutarde-et-lentilles' and is_seed and steps = '["Préchauffer le four à 200 °C. Foncer le moule et tartiner la pâte de moutarde.","Parsemer de comté, puis disposer les tomates en rondelles. Ajouter les herbes, 1 cs d’huile, sel et poivre.","Cuire 35 min.","Cuire les lentilles 25 min et les assaisonner avec l’échalote, le vinaigre et le reste d’huile."]'::jsonb;
update recipes set family = 'roti-four', starch = 'boulgour', seasons = array['automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = null, lunchbox = true, reheats = true, vessel = 'plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 210 °C. Couper la courge en cubes et l’oignon rouge en quartiers.","Mélanger avec 3 cs d’huile, le miel, le paprika, le cumin et le sel. Rôtir 30 min.","Cuire le boulgour 12 min dans 1,5 fois son volume d’eau salée.","Mélanger le boulgour avec les épinards crus et le reste d’huile.","Ajouter la courge rôtie et la feta émiettée, poivrer."]'::jsonb where slug = 'butternut-rotie-boulgour-et-feta' and is_seed and steps = '["Préchauffer le four à 200 °C. Couper la butternut en cubes et l’oignon en quartiers.","Mélanger avec 3 cs d’huile, le cumin, le paprika, le miel, le sel et le poivre. Rôtir 35 min.","Cuire le boulgour 12 min.","Mélanger boulgour, légumes rôtis et épinards, ajouter la feta et le reste d’huile."]'::jsonb;
update recipes set family = 'mijote', starch = 'haricots', seasons = array['hiver']::text[], prep_min = 15, cook_min = 40, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C.","Faire revenir l’oignon, le poireau, les carottes en rondelles et l’ail 6 min dans 2 cs d’huile.","Ajouter les champignons en quartiers 5 min.","Ajouter les tomates, le thym, le laurier, le bouillon, 30 cl d’eau et les haricots égouttés. Cuire 10 min.","Verser dans un plat, parsemer de chapelure et arroser du reste d’huile.","Cuire 30 min au four, jusqu’à ce que la croûte soit dorée. Servir avec le pain."]'::jsonb where slug = 'cassoulet-vegetarien' and is_seed and steps = '["Préchauffer le four à 180 °C. Faire revenir l’oignon, le poireau, l’ail, les carottes et les champignons dans 2 cs d’huile.","Ajouter les haricots égouttés, les tomates, le bouillon, le thym, le laurier et 20 cl d’eau.","Verser dans un plat, couvrir de chapelure mélangée au reste d’huile.","Cuire 35 min jusqu’à ce que le dessus soit doré."]'::jsonb;
update recipes set family = 'bol', starch = 'boulgour', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = 'plaque de four', equipment = array['four']::text[], steps = '["Préchauffer le four à 210 °C. Couper la patate douce en cubes.","Mélanger la patate douce et les pois chiches séchés avec 2 cs d’huile, le paprika, le cumin et le sel. Rôtir 30 min.","Cuire le boulgour 12 min.","Vinaigrette : jus du citron, sauce soja, reste d’huile.","Râper la carotte.","Composer les bols : boulgour, épinards, carotte, légumes rôtis, vinaigrette."]'::jsonb where slug = 'bol-de-boulgour-pois-chiches-rotis-et-legumes' and is_seed and steps = '["Préchauffer le four à 200 °C. Rôtir les pois chiches et la patate douce en dés avec 2 cs d’huile, le cumin et le paprika 30 min.","Cuire le boulgour 12 min.","Préparer la sauce : jus de citron, sauce soja et reste d’huile.","Assembler boulgour, légumes rôtis, carottes râpées et épinards. Napper de sauce. Se mange chaud ou froid."]'::jsonb;
update recipes set family = 'gratin', starch = 'patate douce', seasons = array['automne', 'hiver']::text[], prep_min = 20, cook_min = 45, rest_min = null, lunchbox = true, reheats = true, vessel = 'plat à gratin (30 × 20 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Éplucher les patates douces et les couper en fines rondelles.","Faire décongeler les épinards avec l’ail, les presser.","Battre la crème de riz avec les œufs, la muscade, sel et poivre.","Huiler le plat, alterner patates douces, épinards et chèvre émietté.","Verser l’appareil et cuire 50 min, jusqu’à ce qu’une lame s’enfonce facilement."]'::jsonb where slug = 'gratin-de-patates-douces-et-epinards' and is_seed and steps = '["Préchauffer le four à 180 °C. Couper les patates douces en fines rondelles.","Faire revenir les épinards dégelés avec l’ail dans l’huile.","Battre les œufs avec la crème de riz, la muscade, le sel et le poivre.","Alterner patates douces et épinards dans le plat, verser la crème, ajouter le chèvre. Cuire 45 min."]'::jsonb;
update recipes set family = 'quiche', starch = 'pommes de terre', seasons = array['printemps', 'ete', 'automne', 'hiver']::text[], prep_min = 15, cook_min = 35, rest_min = 10, lunchbox = true, reheats = true, vessel = 'moule à manqué (26 cm)', equipment = array['four']::text[], steps = '["Préchauffer le four à 180 °C. Cuire le brocoli en petits bouquets et les pommes de terre en dés 8 min à l’eau salée.","Faire revenir l’oignon émincé 4 min dans l’huile.","Fouetter les œufs avec la farine, puis le lait, la muscade, le sel, le poivre et la moitié de l’emmental.","Répartir les légumes dans un moule huilé, verser l’appareil.","Parsemer du reste d’emmental et cuire 40 min.","Laisser tiédir 10 min avant de couper."]'::jsonb where slug = 'quiche-sans-pate-au-brocoli' and is_seed and steps = '["Préchauffer le four à 180 °C. Cuire le brocoli en fleurettes 5 min à la vapeur.","Battre les œufs avec la farine, puis le lait, la muscade, le sel, le poivre et l’emmental.","Ajouter le brocoli et l’oignon émincé revenu dans l’huile, verser dans un moule.","Cuire 35 min. Servir avec les pommes de terre cuites à la vapeur."]'::jsonb;
update recipes set family = 'curry', starch = 'riz', seasons = array['hiver']::text[], prep_min = 15, cook_min = 30, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon, l’ail et le gingembre 4 min dans l’huile, ajouter le curry et le curcuma.","Ajouter la patate douce en cubes, les lentilles rincées, le lait de coco et 40 cl d’eau. Saler.","Cuire 10 min, puis ajouter le chou-fleur en petits bouquets et cuire encore 15 min.","Cuire le riz.","Goûter et servir avec la coriandre."]'::jsonb where slug = 'curry-de-legumes-d-hiver-au-lait-de-coco' and is_seed and steps = '["Faire revenir l’oignon, l’ail et le gingembre dans l’huile, ajouter les épices.","Ajouter la patate douce en dés, les lentilles, le lait de coco et 40 cl d’eau. Saler et cuire 10 min.","Ajouter le chou-fleur en petites fleurettes et cuire 15 min.","Servir avec le riz et la coriandre."]'::jsonb;
update recipes set family = 'mijote', starch = 'riz', seasons = array['automne', 'hiver']::text[], prep_min = 10, cook_min = 25, rest_min = null, lunchbox = true, reheats = true, vessel = null, equipment = array[]::text[], steps = '["Faire revenir l’oignon et l’ail 4 min dans l’huile, ajouter le paprika et le cumin 30 s.","Ajouter les pommes de terre en petits cubes, les tomates et 30 cl d’eau. Saler et cuire 15 min.","Ajouter les pois chiches et les épinards, cuire 8 min.","Creuser 4 puits, y casser les œufs, couvrir et cuire 6 min.","Cuire le riz et servir."]'::jsonb where slug = 'ragout-de-pois-chiches-et-epinards-au-paprika-fume' and is_seed and steps = '["Faire revenir l’oignon et l’ail dans l’huile, ajouter le paprika et le cumin.","Ajouter les pommes de terre en petits dés, les tomates et 30 cl d’eau. Saler et cuire 15 min.","Ajouter les pois chiches et les épinards, cuire 8 min.","Cuire les œufs durs 10 min. Servir le ragoût avec le riz et les œufs coupés en deux."]'::jsonb;

-- Astuces : ajoutées à toutes les fiches de départ qui n'en ont pas
update recipes set tips = 'Pour plus de légumes, ajouter 200 g d’épinards ou de petits pois 5 min avant la fin. Conservation : 3 jours au frigo, se congèle sans le riz.' where slug = 'poulet-au-curry-et-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Une peau bien sèche devient croustillante. Les restes de poulet s’effilochent pour une salade ou des wraps. Conservation : 3 jours au frigo.' where slug = 'cuisses-de-poulet-roties-pommes-de-terre-et-carottes' and is_seed and tips is null;
update recipes set tips = 'Garder le reste du bouillon : il fait une excellente base de soupe. Encore meilleure réchauffée. Conservation : 3 jours au frigo, se congèle.' where slug = 'blanquette-de-veau-a-la-creme-de-riz' and is_seed and tips is null;
update recipes set tips = 'Encore meilleur préparé la veille : le gras figé se retire facilement. En cocotte-minute, compter 50 min sous pression. Se congèle très bien.' where slug = 'boeuf-bourguignon' and is_seed and tips is null;
update recipes set tips = 'Un carré de chocolat noir ou 1 cc de cacao ajouté en fin de cuisson donne de la rondeur. Se congèle très bien. Encore meilleur le lendemain.' where slug = 'chili-con-carne' and is_seed and tips is null;
update recipes set tips = 'Ajouter une couche d’épinards ou de haricots verts entre la viande et la purée pour plus de légumes. Se congèle cuit ou cru.' where slug = 'hachis-parmentier' and is_seed and tips is null;
update recipes set tips = 'Se monte la veille et se cuit au dernier moment. Les parts cuites se congèlent une à une.' where slug = 'lasagnes-a-la-bolognaise' and is_seed and tips is null;
update recipes set tips = 'Doubler la sauce et en congeler la moitié pour une soirée express. La sauce se garde 4 jours au frigo.' where slug = 'spaghetti-bolognaise' and is_seed and tips is null;
update recipes set tips = 'Avec des citrons confits (à la place du citron frais), le goût est plus traditionnel : les ajouter avec les olives. Conservation : 3 jours au frigo.' where slug = 'tajine-de-poulet-aux-citrons-et-olives' and is_seed and tips is null;
update recipes set tips = 'Servir avec de la harissa à part pour ceux qui aiment relevé. Le bouillon se congèle séparément.' where slug = 'couscous-au-poulet-et-aux-legumes' and is_seed and tips is null;
update recipes set tips = 'Plat vietnamien (thit kho). Un caramel trop foncé devient amer : mieux vaut l’arrêter un peu tôt. Encore meilleur réchauffé.' where slug = 'porc-au-caramel-et-riz' and is_seed and tips is null;
update recipes set tips = 'Choisir des pommes qui tiennent à la cuisson (Golden, Reine des reinettes). Le filet mignon se dessèche s’il cuit trop longtemps.' where slug = 'porc-aux-pommes-et-a-la-moutarde-puree' and is_seed and tips is null;
update recipes set tips = 'Saler les lentilles seulement en fin de cuisson : elles cuisent plus vite. Se congèle très bien.' where slug = 'saucisses-aux-lentilles' and is_seed and tips is null;
update recipes set tips = 'Plat riche : une grande salade bien vinaigrée l’équilibre. Pas besoin de sel, les lardons et le fromage suffisent.' where slug = 'tartiflette' and is_seed and tips is null;
update recipes set tips = 'Ajouter 200 g de petits pois ou de brocoli pour un plat plus complet. Se réchauffe bien avec un filet de lait.' where slug = 'gratin-de-pates-au-jambon' and is_seed and tips is null;
update recipes set tips = 'Précuire la pâte seule 10 min évite un fond détrempé. Se mange chaude ou froide. Conservation : 3 jours au frigo.' where slug = 'quiche-lorraine-sans-creme' and is_seed and tips is null;
update recipes set tips = 'Les boulettes se congèlent crues. Pour des boulettes moelleuses, ne pas trop pétrir la viande.' where slug = 'boulettes-de-boeuf-a-la-tomate-et-semoule' and is_seed and tips is null;
update recipes set tips = 'Avec des hauts de cuisse désossés, le poulet reste plus moelleux. Parsemer de graines de sésame si on en a.' where slug = 'poulet-teriyaki-brocoli-et-riz' and is_seed and tips is null;
update recipes set tips = 'Recette parfaite pour finir un reste de riz. Ajouter des crevettes ou des carottes en dés pour varier.' where slug = 'riz-cantonais-au-jambon-et-petits-pois' and is_seed and tips is null;
update recipes set tips = 'Les champignons dorent mieux en une seule couche, sans couvercle. Conservation : 2 jours au frigo.' where slug = 'emince-de-dinde-aux-champignons-et-tagliatelles' and is_seed and tips is null;
update recipes set tips = 'Plat de printemps : avec des légumes nouveaux, pas besoin de les éplucher. Se congèle. Meilleur le lendemain.' where slug = 'navarin-d-agneau-printanier' and is_seed and tips is null;
update recipes set tips = 'Un mélange de champignons (de Paris, pleurotes, shiitakés) rend le plat plus parfumé. Conservation : 3 jours au frigo.' where slug = 'poulet-aux-champignons-et-creme-de-riz' and is_seed and tips is null;
update recipes set tips = 'Plat antillais. Les pommes de terre épaississent la sauce en cuisant. Se congèle.' where slug = 'colombo-de-porc' and is_seed and tips is null;
update recipes set tips = 'Servir avec de la moutarde. Le bouillon restant fait une très bonne soupe le lendemain.' where slug = 'potee-au-chou-et-saucisse-de-morteau' and is_seed and tips is null;
update recipes set tips = 'Le bouillon dégraissé se boit en entrée ou se congèle. Les restes de viande font un excellent hachis parmentier.' where slug = 'pot-au-feu' and is_seed and tips is null;
update recipes set tips = 'La sauce épaissit beaucoup en refroidissant : ajouter de l’eau en réchauffant. Plat très rassasiant ; se congèle.' where slug = 'mafe-de-poulet' and is_seed and tips is null;
update recipes set tips = 'En été, avec des tomates bien mûres, c’est un plat de saison très parfumé. Conservation : 3 jours au frigo.' where slug = 'poulet-a-la-provencale' and is_seed and tips is null;
update recipes set tips = 'Utiliser une bière brune pas trop amère. Encore meilleure le lendemain ; se congèle.' where slug = 'carbonade-flamande' and is_seed and tips is null;
update recipes set tips = 'Ne jamais faire cuire le pesto : il perd sa couleur et son goût. Se mange aussi froid en salade.' where slug = 'pates-au-poulet-pesto-et-tomates-cerises' and is_seed and tips is null;
update recipes set tips = 'Bien précuire les courgettes, sinon le gratin rend de l’eau. Conservation : 3 jours au frigo.' where slug = 'gratin-de-courgettes-au-boeuf-hache' and is_seed and tips is null;
update recipes set tips = 'Rôtir les aubergines au four plutôt que les frire : moins grasses et tout aussi fondantes. Se congèle.' where slug = 'moussaka-sans-lactose' and is_seed and tips is null;
update recipes set tips = 'Le jus citronné du plat est la meilleure sauce : ne pas le jeter. Se mange aussi froid.' where slug = 'poulet-au-citron-et-au-thym-boulgour' and is_seed and tips is null;
update recipes set tips = 'La polenta durcit en refroidissant : le lendemain, la couper en tranches et la faire griller à la poêle.' where slug = 'saucisses-a-la-tomate-et-polenta' and is_seed and tips is null;
update recipes set tips = 'La patate douce épaissit la sauce et la rend légèrement sucrée. Se congèle sans le riz.' where slug = 'dinde-au-curry-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Le secret du wok : un feu très vif et pas trop d’ingrédients à la fois, sinon tout bout au lieu de sauter.' where slug = 'wok-de-boeuf-aux-legumes-et-nouilles' and is_seed and tips is null;
update recipes set tips = 'Plat très riche : une salade verte à côté. Se réchauffe et se congèle très bien.' where slug = 'cassoulet-express' and is_seed and tips is null;
update recipes set tips = 'Les pommes de terre donnent de la tenue à la purée de patate douce. Se congèle en portions.' where slug = 'parmentier-de-patate-douce-au-poulet' and is_seed and tips is null;
update recipes set tips = 'Prêt en 25 min avec une seule poêle. Remplacer la saucisse par des pois chiches pour une version végétarienne.' where slug = 'gnocchis-poeles-saucisse-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Le chorizo est déjà très assaisonné : peu de sel. Un trait d’huile d’olive à la fin arrondit la sauce.' where slug = 'pates-au-chorizo-et-a-la-tomate' and is_seed and tips is null;
update recipes set tips = 'Plat unique façon paella, sans surveiller. Le riz au fond qui accroche un peu est un régal.' where slug = 'riz-au-poulet-et-chorizo' and is_seed and tips is null;
update recipes set tips = 'Plat hongrois. Une cuillère de yaourt au soja nature sur le dessus remplace la crème aigre. Se congèle.' where slug = 'goulash-de-boeuf' and is_seed and tips is null;
update recipes set tips = 'Inspiré du paprikash hongrois. Mélanger paprika doux et un peu de paprika fumé pour plus de caractère.' where slug = 'poulet-au-paprika-et-creme-de-riz' and is_seed and tips is null;
update recipes set tips = 'Astuce : la marinade d’une nuit rend le poulet très tendre. Conservation : 3 jours au frigo, se congèle très bien (sans le riz).' where slug = 'poulet-yassa-au-citron-et-aux-oignons' and is_seed and tips is null;
update recipes set tips = 'Astuce : pour une sauce plus lisse, mixer la base tomate-oignons avant de remettre le poulet. Conservation : 3 jours au frigo, se congèle.' where slug = 'poulet-tikka-masala' and is_seed and tips is null;
update recipes set tips = 'Plat doux, sans piment : idéal si on n’aime pas les plats relevés. Sans mixeur, utiliser 2 cs de beurre de cacahuète à la place des cajous mixées.' where slug = 'poulet-korma-aux-noix-de-cajou-et-riz-complet' and is_seed and tips is null;
update recipes set tips = 'Astuce : si la sauce brûle sur les bords du plat, ajouter un fond d’eau à mi-cuisson. Les pilons se mangent aussi froids, dans la boîte à lunch.' where slug = 'pilons-de-poulet-laques-miel-et-sesame-riz-et-brocoli' and is_seed and tips is null;
update recipes set tips = 'Le céleri-rave donne une purée légère et parfumée ; on peut le remplacer par plus de pommes de terre. Conservation : 3 jours au frigo.' where slug = 'poulet-au-cidre-et-aux-pommes-puree-de-celeri' and is_seed and tips is null;
update recipes set tips = 'Piquant : 2 cs de pâte = moyen. Commencer par 1 cs si on craint le piment. Conservation : 2 jours au frigo.' where slug = 'poulet-thai-au-curry-vert-et-legumes-croquants' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, garder la garniture et les tortillas séparées et monter au dernier moment. Le guacamole noircit vite : le faire juste avant de manger.' where slug = 'fajitas-de-poulet-guacamole-et-mais' and is_seed and tips is null;
update recipes set tips = 'Astuce : on peut aussi servir en assiette avec du boulgour. La sauce tahini se garde 4 jours au frigo.' where slug = 'poulet-shawarma-pitas-et-sauce-tahini' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch : sauce et croûtons à part, à ajouter au moment de manger.' where slug = 'salade-cesar-au-poulet-et-croutons-maison' and is_seed and tips is null;
update recipes set tips = 'Encore meilleur réchauffé. Conservation : 3 jours au frigo, se congèle.' where slug = 'poulet-chasseur-pommes-de-terre-persillees' and is_seed and tips is null;
update recipes set tips = 'Le sarrasin est riche en fibres et sans gluten. Il se réchauffe très bien à la poêle.' where slug = 'kasha-au-poulet-champignons-et-oignons' and is_seed and tips is null;
update recipes set tips = 'Se fait aussi au barbecue ou à la plancha. Sans piques, cuire les cubes de dinde et les légumes en poêlée.' where slug = 'brochettes-de-dinde-au-citron-et-orzo-a-la-tomate' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, réchauffer les escalopes au four ou à la poêle plutôt qu’au micro-ondes pour garder le croustillant.' where slug = 'escalopes-de-dinde-panees-puree-de-patate-douce-et-haricots-verts' and is_seed and tips is null;
update recipes set tips = 'Mélange sucré-salé façon tajine, prêt en 45 min. Conservation : 3 jours au frigo.' where slug = 'saute-de-dinde-aux-abricots-et-ras-el-hanout-semoule' and is_seed and tips is null;
update recipes set tips = 'Plat de fête accessible. Réchauffer les tranches de magret 1 min seulement pour ne pas les dessécher.' where slug = 'magret-de-canard-sauce-a-l-orange-et-puree-de-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Le confit est déjà salé : goûter avant d’ajouter du sel. Se congèle très bien en portions.' where slug = 'parmentier-de-canard-confit' and is_seed and tips is null;
update recipes set tips = 'Le lapin est une viande maigre et riche en protéines. On peut le remplacer par des hauts de cuisse de poulet (40 min de cuisson).' where slug = 'lapin-a-la-moutarde-et-tagliatelles' and is_seed and tips is null;
update recipes set tips = 'Se fait aussi en cocotte-minute : 45 min sous pression puis 10 min avec les pommes de terre. Encore meilleur le lendemain ; se congèle.' where slug = 'boeuf-aux-carottes' and is_seed and tips is null;
update recipes set tips = 'La joue de bœuf devient très fondante après une longue cuisson. Préparer la veille : la sauce est meilleure et on retire facilement le gras figé.' where slug = 'joues-de-boeuf-confites-au-vin-rouge-polenta-cremeuse' and is_seed and tips is null;
update recipes set tips = 'La poire attendrit la viande : ne pas la supprimer (une pomme marche aussi).' where slug = 'boeuf-bulgogi-riz-et-concombre-marine' and is_seed and tips is null;
update recipes set tips = 'Plat cambodgien. La sauce citron vert et poivre est indispensable.' where slug = 'boeuf-loc-lac-et-riz-a-la-tomate' and is_seed and tips is null;
update recipes set tips = 'Pour le lendemain, garder bouillon, nouilles et viande séparés, et cuire le bœuf 1 min dans le bouillon bouillant au moment de manger.' where slug = 'pho-au-boeuf-soupe-vietnamienne' and is_seed and tips is null;
update recipes set tips = 'Avec du bœuf haché 15 %, la recette marche aussi. Les keftas se congèlent crues.' where slug = 'keftas-d-agneau-a-la-menthe-boulgour-et-salade-de-concombre' and is_seed and tips is null;
update recipes set tips = 'Choisir des pains à burger sans lait ni beurre (lire l’étiquette). Pour le lendemain, garder le steak à part et le réchauffer à la poêle avant de monter le burger.' where slug = 'burgers-maison-au-cheddar-et-potatoes-au-four' and is_seed and tips is null;
update recipes set tips = 'Les feuilles de lasagnes remplacent les tubes de cannellonis, plus faciles à garnir. Se congèle cuit.' where slug = 'cannellonis-boeuf-epinards-et-tomate' and is_seed and tips is null;
update recipes set tips = 'Ne pas laisser bouillir le bœuf dans la sauce : il durcirait.' where slug = 'boeuf-stroganoff-a-la-creme-de-riz-et-tagliatelles' and is_seed and tips is null;
update recipes set tips = 'La daube se fait idéalement la veille. Conservation : 4 jours au frigo, se congèle.' where slug = 'daube-provencale-a-l-orange-et-aux-olives' and is_seed and tips is null;
update recipes set tips = 'La garniture se réchauffe très bien ; monter les tacos au dernier moment.' where slug = 'tacos-de-boeuf-aux-haricots-noirs-et-salsa-de-mais' and is_seed and tips is null;
update recipes set tips = 'Le concentré de tomate remplace le tamarin, difficile à trouver. Les nouilles collent si elles trempent trop longtemps.' where slug = 'pad-thai-au-poulet' and is_seed and tips is null;
update recipes set tips = 'Un thermomètre de cuisson évite de dessécher le filet mignon. Le lendemain, servir les tranches tièdes plutôt que très chaudes.' where slug = 'filet-mignon-en-croute-d-herbes-puree-de-celeri-et-carottes-roties' and is_seed and tips is null;
update recipes set tips = 'Le reste d’ananas se garde 3 jours au frigo ou se mange en dessert.' where slug = 'porc-a-l-ananas-aigre-doux-riz' and is_seed and tips is null;
update recipes set tips = 'La cuisson douce sous aluminium rend la viande fondante ; ne pas la sauter.' where slug = 'travers-de-porc-laques-et-potatoes' and is_seed and tips is null;
update recipes set tips = 'Les flageolets apportent fibres et protéines végétales. Côtes épaisses : finir 5 min au four à 180 °C.' where slug = 'cotes-de-porc-flageolets-a-la-tomate-et-au-thym' and is_seed and tips is null;
update recipes set tips = 'Plat réunionnais. Avec des saucisses fumées, c’est plus traditionnel.' where slug = 'rougail-saucisse' and is_seed and tips is null;
update recipes set tips = 'En cocotte-minute : 1 h sous pression. La viande se congèle en portions.' where slug = 'porc-effiloche-wraps-et-salade-de-chou-rouge' and is_seed and tips is null;
update recipes set tips = 'Ne pas faire bouillir le miso : il perd son goût. Pour le lendemain, garder nouilles et bouillon séparés.' where slug = 'ramen-au-porc-et-oeuf-mollet' and is_seed and tips is null;
update recipes set tips = 'Le pak choï se remplace par du chou chinois ou du brocoli.' where slug = 'nouilles-sautees-au-porc-et-pak-choi' and is_seed and tips is null;
update recipes set tips = 'Les pickles se gardent une semaine au frigo. Se mange tiède ou froid, parfait en boîte à lunch.' where slug = 'bol-de-porc-caramelise-facon-banh-mi' and is_seed and tips is null;
update recipes set tips = 'Version avec deux viandes seulement, moins grasse que la choucroute traditionnelle. Encore meilleure réchauffée.' where slug = 'choucroute-garnie-legere' and is_seed and tips is null;
update recipes set tips = 'La vraie carbonara n’a pas de crème : c’est l’œuf et l’eau des pâtes qui font la sauce. Le lendemain, la réchauffer à la poêle avec 2 cs d’eau en remuant.' where slug = 'spaghetti-carbonara-sans-creme' and is_seed and tips is null;
update recipes set tips = '6 galettes pour 4 portions (1 ou 2 par personne). Le lendemain, les réchauffer 3 min à la poêle à couvert.' where slug = 'galettes-completes-jambon-oeuf-et-fromage' and is_seed and tips is null;
update recipes set tips = 'Bien égoutter les poireaux, sinon le gratin rend de l’eau.' where slug = 'gratin-de-poireaux-au-jambon-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'La plaque préchauffée donne une pâte croustillante. Se mange aussi froide.' where slug = 'tarte-flambee-aux-oignons-et-lardons' and is_seed and tips is null;
update recipes set tips = '2 pizzas pour 4 portions. Bien égoutter la mozzarella sur du papier absorbant.' where slug = 'pizza-jambon-champignons-et-mozzarella' and is_seed and tips is null;
update recipes set tips = 'Harissa : 1 cs = relevé. En mettre moins si on craint le piquant.' where slug = 'merguez-legumes-rotis-a-la-harissa-et-semoule' and is_seed and tips is null;
update recipes set tips = 'Soupe complète et riche en fibres. Elle épaissit en refroidissant : ajouter de l’eau en réchauffant. Se congèle.' where slug = 'soupe-de-pois-casses-au-lard-fume' and is_seed and tips is null;
update recipes set tips = 'Plat sucré-salé de fête. Se prépare la veille ; se congèle.' where slug = 'tajine-d-agneau-aux-pruneaux-et-amandes' and is_seed and tips is null;
update recipes set tips = 'Inspiré du saag gosht indien. Se congèle très bien.' where slug = 'curry-d-agneau-aux-epinards' and is_seed and tips is null;
update recipes set tips = 'Le riz cuit dans le jus des tomates : il est très parfumé. Les tomates farcies se réchauffent bien.' where slug = 'tomates-farcies-et-riz' and is_seed and tips is null;
update recipes set tips = 'Choisir des courgettes droites et moyennes. Les rondes de Nice marchent aussi.' where slug = 'courgettes-farcies-au-boeuf-et-boulgour' and is_seed and tips is null;
update recipes set tips = 'On ne mange pas la citronnelle ni le gingembre en tranches : les laisser de côté.' where slug = 'tom-kha-kai-soupe-de-poulet-coco-citronnelle' and is_seed and tips is null;
update recipes set tips = 'Salade fraîche et complète. Dans la boîte à lunch, mettre la sauce à part.' where slug = 'salade-de-boeuf-thaie-et-nouilles-de-riz' and is_seed and tips is null;
update recipes set tips = 'Parfait au barbecue. Faire tremper les piques en bois 30 min pour qu’elles ne brûlent pas.' where slug = 'brochettes-de-porc-au-paprika-fume-et-pommes-de-terre-grillees' and is_seed and tips is null;
update recipes set tips = 'Pas besoin de sel : le jambon cru suffit.' where slug = 'saltimbocca-de-dinde-au-jambon-cru-gnocchis-poeles' and is_seed and tips is null;
update recipes set tips = 'Grand classique lyonnais. Presser les gousses d’ail confites sur le riz.' where slug = 'poulet-au-vinaigre-et-a-la-tomate-riz' and is_seed and tips is null;
update recipes set tips = 'L’orge perlé est riche en fibres et reste ferme au réchauffage.' where slug = 'orge-perle-facon-pilaf-poulet-et-poireaux' and is_seed and tips is null;
update recipes set tips = 'Plat d’hiver complet. Le petit épeautre se remplace par de l’orge perlé.' where slug = 'petit-epeautre-mijote-aux-saucisses-et-legumes' and is_seed and tips is null;
update recipes set tips = 'La sauce cacahuète se garde 4 jours au frigo ; la détendre avec un peu d’eau chaude.' where slug = 'poulet-satay-sauce-cacahuete-nouilles-et-concombre' and is_seed and tips is null;
update recipes set tips = 'Avec des crevettes crues, compter 3 à 4 min de cuisson. Au réchauffage, juste tiédir. Conservation : 2 jours au frigo.' where slug = 'curry-de-crevettes-au-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Bien égoutter le poisson pour éviter un parmentier qui rend de l’eau. Se congèle en portions.' where slug = 'parmentier-de-colin' and is_seed and tips is null;
update recipes set tips = 'Un pavé surgelé se cuit sans décongeler : compter 20 min au lieu de 12. Au réchauffage, quelques secondes au micro-ondes suffisent.' where slug = 'saumon-au-four-pommes-de-terre-et-haricots-verts' and is_seed and tips is null;
update recipes set tips = 'Ajouter 1 cs de câpres ou le zeste d’un citron pour réveiller la sauce. Plat de placard, toujours faisable.' where slug = 'pates-au-thon-et-a-la-tomate' and is_seed and tips is null;
update recipes set tips = 'Épépiner les tomates évite une quiche détrempée. Bonne chaude ou froide.' where slug = 'quiche-thon-tomate-et-moutarde' and is_seed and tips is null;
update recipes set tips = 'Cuire le poisson sur les légumes à couvert le garde moelleux. En hiver, prendre une boîte de tomates concassées.' where slug = 'colin-a-la-provencale-et-riz' and is_seed and tips is null;
update recipes set tips = 'Secouer la poêle au lieu de remuer pour garder de beaux morceaux de poisson.' where slug = 'cabillaud-au-lait-de-coco-et-gingembre' and is_seed and tips is null;
update recipes set tips = 'Ne pas remuer le riz pendant la cuisson : un peu de riz qui accroche au fond est recherché.' where slug = 'paella-express-aux-crevettes-et-colin' and is_seed and tips is null;
update recipes set tips = 'La chermoula se prépare la veille : le poisson n’en est que plus parfumé.' where slug = 'tajine-de-poisson-aux-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Le miel brûle vite : laquer le saumon à feu moyen, pas à feu vif.' where slug = 'saumon-teriyaki-et-nouilles-sautees' and is_seed and tips is null;
update recipes set tips = 'Un peu de zeste de citron dans la béchamel relève le saumon. Se congèle en parts.' where slug = 'lasagnes-saumon-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Le poisson cuit dans le gratin : il reste moelleux. Se congèle.' where slug = 'gratin-de-poisson-aux-poireaux' and is_seed and tips is null;
update recipes set tips = 'Les galettes se congèlent crues ou cuites. Se mangent aussi froides.' where slug = 'galettes-de-thon-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'La chapelure dorée remplace le parmesan, comme en Sicile. Les sardines en boîte apportent calcium et oméga-3.' where slug = 'spaghetti-aux-sardines-et-citron' and is_seed and tips is null;
update recipes set tips = 'Parfait pour finir un reste de riz. Ajouter les crevettes cuites à la fin pour qu’elles restent tendres.' where slug = 'riz-frit-aux-crevettes' and is_seed and tips is null;
update recipes set tips = 'Soupe-repas inspirée de la chowder américaine. Ne pas faire bouillir après avoir ajouté le lait.' where slug = 'chaudree-de-poisson-au-mais' and is_seed and tips is null;
update recipes set tips = 'Le saumon ne doit pas recuire dans la sauce : juste le réchauffer.' where slug = 'pates-au-saumon-et-creme-de-riz' and is_seed and tips is null;
update recipes set tips = 'Le jus des papillotes parfume le boulgour : le verser dessus.' where slug = 'saumon-en-papillote-et-boulgour-aux-legumes' and is_seed and tips is null;
update recipes set tips = 'Avec les pois chiches et le pain, un plat complet, très riche en protéines et en fibres.' where slug = 'cabillaud-a-la-tomate-et-aux-pois-chiches' and is_seed and tips is null;
update recipes set tips = 'Bien égoutter les courgettes après les avoir poêlées. Se mange tiède ou froid.' where slug = 'gratin-de-courgettes-au-thon' and is_seed and tips is null;
update recipes set tips = 'Sans mixeur, hacher le poisson au couteau. Les boulettes se congèlent crues.' where slug = 'boulettes-de-poisson-sauce-tomate-et-semoule' and is_seed and tips is null;
update recipes set tips = 'Ajouter le poisson seulement à la fin pour qu’il ne se défasse pas.' where slug = 'couscous-de-poisson' and is_seed and tips is null;
update recipes set tips = 'Des légumes surgelés pour wok gagnent du temps ; les faire sauter encore congelés.' where slug = 'wok-de-crevettes-aux-legumes-et-riz' and is_seed and tips is null;
update recipes set tips = 'Bon tiède ou froid, idéal en boîte à lunch.' where slug = 'bol-de-boulgour-au-saumon-epinards-et-citron' and is_seed and tips is null;
update recipes set tips = 'Avec du paprika fumé, le goût rappelle le chorizo sans viande.' where slug = 'cabillaud-au-paprika-fume-et-pommes-de-terre-roties' and is_seed and tips is null;
update recipes set tips = 'Décortiquées, les moules se réchauffent bien. Le jus des moules est salé : ne pas saler la sauce.' where slug = 'moules-a-la-tomate-et-au-chorizo-pates' and is_seed and tips is null;
update recipes set tips = 'Spécialité charentaise. Les moules sont riches en fer et en protéines pour très peu de calories.' where slug = 'mouclade-au-curry-et-riz' and is_seed and tips is null;
update recipes set tips = 'Les encornets se cuisent soit très vite (2 min), soit longtemps (35 min et plus). Se congèle.' where slug = 'encornets-a-la-tomate-riz-pilaf' and is_seed and tips is null;
update recipes set tips = 'Cuisson express à feu très vif : 3 min maximum. Au réchauffage, juste tiédir.' where slug = 'encornets-sautes-a-l-ail-et-au-persil-orzo-au-citron' and is_seed and tips is null;
update recipes set tips = 'La cousine catalane de la paella, avec des pâtes. Les bords un peu grillés au fond de la poêle sont les meilleurs.' where slug = 'fideua-aux-crevettes-et-encornets' and is_seed and tips is null;
update recipes set tips = 'Des crevettes crues donnent un bien meilleur résultat que des crevettes cuites, qui durcissent.' where slug = 'spaghetti-aux-crevettes-courgettes-et-citron' and is_seed and tips is null;
update recipes set tips = 'L’ananas adoucit le piquant de la pâte de curry rouge.' where slug = 'curry-rouge-de-crevettes-a-l-ananas' and is_seed and tips is null;
update recipes set tips = 'Les udon sont des nouilles épaisses de blé, très moelleuses. On les trouve précuites au rayon asiatique.' where slug = 'udon-sautes-aux-crevettes-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Les brochettes se mangent tièdes ou froides : idéal pour la boîte à lunch.' where slug = 'brochettes-de-crevettes-salade-de-riz-a-la-mangue' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, couper l’avocat le matin même avec un filet de citron.' where slug = 'poke-bowl-au-saumon-snacke-mangue-et-edamame' and is_seed and tips is null;
update recipes set tips = 'La cuisson à l’unilatérale donne une peau croustillante et une chair moelleuse. Au réchauffage, quelques secondes au micro-ondes suffisent.' where slug = 'saumon-a-l-unilaterale-poireaux-fondants-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Le saumon cuit dans le gratin et reste moelleux. Se congèle.' where slug = 'gratin-de-pates-au-saumon-et-brocoli' and is_seed and tips is null;
update recipes set tips = 'Se mange chaude ou froide. Conservation : 2 jours au frigo.' where slug = 'quiche-au-saumon-epinards-et-aneth' and is_seed and tips is null;
update recipes set tips = 'Les pâtes complètes apportent des fibres et tiennent bien au frigo. Salade de boîte à lunch idéale.' where slug = 'salade-de-pates-au-saumon-fume-concombre-et-aneth' and is_seed and tips is null;
update recipes set tips = 'La truite remplace le saumon pour moins cher, avec autant d’oméga-3.' where slug = 'truite-en-papillote-fenouil-et-orange-boulgour' and is_seed and tips is null;
update recipes set tips = 'Version sans beurre du classique ; l’huile d’olive et le citron font une sauce très parfumée.' where slug = 'truite-aux-amandes-pommes-vapeur-et-haricots-verts' and is_seed and tips is null;
update recipes set tips = 'Le maquereau est un des poissons les plus riches en oméga-3 et l’un des moins chers.' where slug = 'maquereaux-grilles-lentilles-vertes-a-la-moutarde' and is_seed and tips is null;
update recipes set tips = 'La moutarde équilibre le goût prononcé du maquereau.' where slug = 'maquereaux-au-four-moutarde-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Recette de placard, très économique et riche en oméga-3. Les câpres et le maquereau salent : goûter avant de saler.' where slug = 'pates-completes-au-maquereau-tomates-et-capres' and is_seed and tips is null;
update recipes set tips = 'Les sardines en boîte apportent calcium (arêtes comprises) et oméga-3.' where slug = 'salade-de-pommes-de-terre-sardines-et-oignon-rouge' and is_seed and tips is null;
update recipes set tips = 'Version « boîte à lunch » avec pommes de terre et haricots verts. Vinaigrette à part.' where slug = 'salade-nicoise' and is_seed and tips is null;
update recipes set tips = 'Sans cuisson. Meilleure après quelques heures au frigo : parfaite pour le lendemain.' where slug = 'salade-toscane-de-haricots-blancs-au-thon' and is_seed and tips is null;
update recipes set tips = 'Version maison des bâtonnets de poisson, cuite au four. Bien décongeler et éponger le poisson.' where slug = 'poisson-pane-au-four-frites-de-patate-douce-et-petits-pois-a-la-menthe' and is_seed and tips is null;
update recipes set tips = 'La sauce vierge se fait 30 min à l’avance : elle n’en est que meilleure.' where slug = 'lieu-noir-sauce-vierge-semoule-et-courgettes' and is_seed and tips is null;
update recipes set tips = 'Le lieu noir est ferme et pas cher, parfait pour les currys. Le cabillaud marche aussi.' where slug = 'curry-de-poisson-au-lait-de-coco-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Le lendemain, réchauffer le poisson à la poêle et monter les tacos au moment de manger.' where slug = 'tacos-de-poisson-chou-rouge-et-sauce-citron-vert' and is_seed and tips is null;
update recipes set tips = 'Recette basque (« merluza en salsa verde »). Secouer la poêle plutôt que remuer pour garder le poisson entier.' where slug = 'merlu-en-sauce-verte-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Cuisson vapeur douce, très peu de matière grasse : un des plats les plus légers de la base.' where slug = 'cabillaud-au-gingembre-en-papillote-riz-et-pak-choi' and is_seed and tips is null;
update recipes set tips = 'Plat anglo-indien. Le haddock est fumé et salé : ne pas ajouter de sel.' where slug = 'kedgeree-riz-au-haddock-curry-et-oeufs' and is_seed and tips is null;
update recipes set tips = 'Version de semaine de la bouillabaisse, avec des poissons surgelés. Ne pas faire bouillir fort une fois le poisson ajouté.' where slug = 'soupe-de-poisson-facon-bouillabaisse-croutons-a-l-ail' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, garder les nouilles à part et réchauffer le bouillon seul.' where slug = 'soupe-thaie-aux-crevettes-et-nouilles-tom-yum' and is_seed and tips is null;
update recipes set tips = 'La chermoula est une marinade marocaine aux herbes ; elle se garde 3 jours au frigo.' where slug = 'poisson-a-la-chermoula-carottes-et-pois-chiches-rotis' and is_seed and tips is null;
update recipes set tips = 'Les lentilles complètent les protéines du saumon : plat très rassasiant.' where slug = 'dahl-de-lentilles-corail-au-saumon' and is_seed and tips is null;
update recipes set tips = 'Se mange chaude ou froide. Le saumon fumé est salé : peu de sel dans les œufs.' where slug = 'frittata-au-saumon-fume-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Le lendemain, réchauffer les parts à la poêle à couvert : la pâte redevient croustillante.' where slug = 'pizza-au-thon-oignon-rouge-et-olives' and is_seed and tips is null;
update recipes set tips = 'Traditionnellement faite avec de l’huile de palme ; le paprika lui donne la même couleur.' where slug = 'moqueca-ragout-bresilien-de-poisson-au-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Inspiré du youvetsi grec. Tout cuit dans un seul plat.' where slug = 'orzo-aux-crevettes-tomate-et-feta-au-four' and is_seed and tips is null;
update recipes set tips = 'Le petit épeautre se cuit à l’avance et se garde 4 jours au frigo.' where slug = 'saumon-roti-miel-moutarde-petit-epeautre-et-brocoli' and is_seed and tips is null;
update recipes set tips = 'Prêt en 25 min. Les gnocchis dorés à la poêle sans précuisson sont plus savoureux.' where slug = 'gnocchis-au-saumon-epinards-et-creme-de-riz' and is_seed and tips is null;
update recipes set tips = '6 galettes pour 4 portions. Le lendemain, réchauffer à la poêle à couvert.' where slug = 'galettes-de-sarrasin-au-saumon-fume-et-poireaux' and is_seed and tips is null;
update recipes set tips = 'Un filet de citron à la fin réveille les épices. Se congèle très bien.' where slug = 'curry-de-pois-chiches-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Le dahl épaissit en refroidissant : le détendre avec un peu d’eau au réchauffage. Se congèle.' where slug = 'dahl-de-lentilles-corail' and is_seed and tips is null;
update recipes set tips = 'Les lentilles donnent la texture de la viande hachée. Servir avec avocat ou yaourt au soja. Se congèle.' where slug = 'chili-sin-carne' and is_seed and tips is null;
update recipes set tips = 'Bien cuire les légumes avant pour qu’ils ne rendent pas d’eau. Se congèle en parts.' where slug = 'lasagnes-aux-legumes-du-soleil' and is_seed and tips is null;
update recipes set tips = 'Les lentilles apportent les protéines qui manquent au gratin. Le gratin se réchauffe très bien.' where slug = 'gratin-dauphinois-et-salade-de-lentilles' and is_seed and tips is null;
update recipes set tips = 'Les poireaux doivent être bien égouttés. Bonne chaude ou froide.' where slug = 'quiche-aux-poireaux-et-au-chevre' and is_seed and tips is null;
update recipes set tips = 'Les pâtes gonflent en refroidissant : ajouter de l’eau au réchauffage. Se congèle sans les pâtes.' where slug = 'minestrone' and is_seed and tips is null;
update recipes set tips = 'Soupe-repas riche en protéines grâce aux lentilles. Se congèle.' where slug = 'soupe-de-lentilles-corail-carottes-et-cumin' and is_seed and tips is null;
update recipes set tips = 'Cuire les légumes séparément garde leur goût. La ratatouille est encore meilleure le lendemain.' where slug = 'ratatouille-oeufs-et-semoule' and is_seed and tips is null;
update recipes set tips = 'Les lentilles remplacent la viande sans perdre en protéines. Se congèle.' where slug = 'moussaka-vegetarienne-aux-lentilles' and is_seed and tips is null;
update recipes set tips = 'Classique sicilien. Saler les aubergines après la cuisson, pas avant : elles absorbent moins d’huile.' where slug = 'pates-alla-norma-aubergines-tomate-mozzarella' and is_seed and tips is null;
update recipes set tips = 'Recette en un plat, sans précuisson des gnocchis.' where slug = 'gnocchis-gratines-tomate-mozzarella' and is_seed and tips is null;
update recipes set tips = 'Garder l’huile de cuisson des pommes de terre pour une autre recette. La tortilla est parfaite en boîte à lunch.' where slug = 'tortilla-de-patatas' and is_seed and tips is null;
update recipes set tips = 'Sans poêle allant au four, retourner la frittata sur une assiette pour cuire l’autre face.' where slug = 'frittata-de-courgettes-a-la-feta-et-boulgour' and is_seed and tips is null;
update recipes set tips = 'Servir avec de la harissa à part. Le bouillon se congèle.' where slug = 'couscous-aux-legumes-et-pois-chiches' and is_seed and tips is null;
update recipes set tips = 'Ajouter des amandes grillées pour du croquant. Encore meilleur le lendemain.' where slug = 'tajine-de-legumes-aux-abricots' and is_seed and tips is null;
update recipes set tips = 'Les œufs dans la béchamel apportent des protéines et une sauce plus tenue.' where slug = 'gratin-de-chou-fleur-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'C’est la recette traditionnelle de Ligurie, d’où vient le pesto. Bonne aussi froide.' where slug = 'pates-au-pesto-haricots-verts-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Bien sécher les pois chiches pour des falafels qui se tiennent. Ils se congèlent crus.' where slug = 'falafels-au-four-et-semoule-aux-herbes' and is_seed and tips is null;
update recipes set tips = 'Presser le tofu le rend plus ferme et plus savoureux.' where slug = 'wok-de-tofu-brocoli-et-nouilles' and is_seed and tips is null;
update recipes set tips = 'Un riz froid de la veille saute sans coller.' where slug = 'riz-saute-au-tofu-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Les champignons hachés donnent du goût « viande ». Se congèle.' where slug = 'parmentier-vegetarien-aux-lentilles' and is_seed and tips is null;
update recipes set tips = 'Ajouter des petits pois ou un œuf mollet pour plus de protéines.' where slug = 'pates-aux-champignons-et-creme-de-riz' and is_seed and tips is null;
update recipes set tips = 'La polenta se fige en refroidissant : le lendemain, la poêler en tranches.' where slug = 'polenta-cremeuse-et-poelee-de-champignons' and is_seed and tips is null;
update recipes set tips = 'Rôti, le chou-fleur devient sucré et noisette. Bon froid en salade.' where slug = 'chou-fleur-roti-au-curcuma-pois-chiches-et-boulgour' and is_seed and tips is null;
update recipes set tips = 'Plat réconfortant et très économique. Se congèle.' where slug = 'lentilles-mijotees-aux-carottes' and is_seed and tips is null;
update recipes set tips = 'Bien presser les épinards : c’est le secret de lasagnes qui se tiennent.' where slug = 'lasagnes-epinards-et-chevre' and is_seed and tips is null;
update recipes set tips = 'Laisser dégorger les tomates 10 min sur du papier absorbant pour une pâte croustillante.' where slug = 'tarte-a-la-tomate-moutarde-et-lentilles' and is_seed and tips is null;
update recipes set tips = 'Ajouter des pois chiches à rôtir avec la courge pour plus de protéines.' where slug = 'butternut-rotie-boulgour-et-feta' and is_seed and tips is null;
update recipes set tips = 'Ajouter des saucisses végétales ou du tofu fumé pour plus de protéines. Se congèle.' where slug = 'cassoulet-vegetarien' and is_seed and tips is null;
update recipes set tips = 'Bon tiède ou froid, idéal en boîte à lunch.' where slug = 'bol-de-boulgour-pois-chiches-rotis-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Couper les rondelles fines et régulières pour une cuisson homogène.' where slug = 'gratin-de-patates-douces-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Plus légère qu’une quiche classique. Se mange chaude ou froide.' where slug = 'quiche-sans-pate-au-brocoli' and is_seed and tips is null;
update recipes set tips = 'Les lentilles corail fondent et épaississent la sauce tout en apportant des protéines.' where slug = 'curry-de-legumes-d-hiver-au-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Inspiré des « espinacas con garbanzos » andalouses. Se réchauffe très bien.' where slug = 'ragout-de-pois-chiches-et-epinards-au-paprika-fume' and is_seed and tips is null;
update recipes set tips = 'Se mange tiède ou froid. Pour la boîte à lunch, couper l’avocat le jour même et garder la sauce à part.' where slug = 'buddha-bowl-patate-douce-pois-chiches-et-sauce-tahini' and is_seed and tips is null;
update recipes set tips = 'Version sans poivron du plat maghrébin. Pour le lendemain, cuire les œufs un peu plus (10 min) et réchauffer doucement.' where slug = 'chakchouka-aux-pois-chiches-et-feta' and is_seed and tips is null;
update recipes set tips = 'Le halloumi est un fromage qui ne fond pas : il se grille. Le taboulé libanais contient beaucoup plus d’herbes que de boulgour.' where slug = 'halloumi-grille-taboule-aux-herbes-et-houmous' and is_seed and tips is null;
update recipes set tips = 'Presser le tofu est l’étape clé : il dore mieux et absorbe la sauce. La sauce poisson n’est pas végétarienne, d’où la sauce soja.' where slug = 'curry-vert-de-tofu-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Ajouter le tofu à la toute fin pour qu’il reste croustillant.' where slug = 'tofu-croustillant-sauce-aigre-douce-riz' and is_seed and tips is null;
update recipes set tips = 'Plat du Sichuan, normalement très épicé : ajuster le piment.' where slug = 'mapo-tofu-aux-champignons' and is_seed and tips is null;
update recipes set tips = 'Le tempeh (soja fermenté) est très riche en protéines et en fibres.' where slug = 'tempeh-laque-au-miso-riz-complet-et-brocoli' and is_seed and tips is null;
update recipes set tips = 'Les soba (nouilles de sarrasin) se mangent souvent froides au Japon. Salade de boîte à lunch idéale.' where slug = 'salade-de-soba-tofu-edamame-et-sauce-sesame' and is_seed and tips is null;
update recipes set tips = 'Ne jamais faire bouillir le miso. Pour le lendemain, garder nouilles et bouillon séparés.' where slug = 'soupe-d-udon-au-miso-champignons-et-pak-choi' and is_seed and tips is null;
update recipes set tips = 'Le gochujang coréen est remplacé ici par une sauce tomate-miel-piment. Pour le lendemain, cuire l’œuf plus longtemps.' where slug = 'bibimbap-vegetarien' and is_seed and tips is null;
update recipes set tips = 'Les pois cassés remplacent les lentilles : dahl plus épais, très riche en fibres. Se congèle.' where slug = 'dahl-de-pois-casses-au-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Curry sec du nord de l’Inde. Se réchauffe très bien.' where slug = 'aloo-gobi-aux-pois-chiches-curry-de-chou-fleur-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Inspiré du saag paneer : le halloumi remplace le paneer, introuvable en supermarché.' where slug = 'epinards-epices-au-halloumi-riz-basmati' and is_seed and tips is null;
update recipes set tips = 'Le cacao (sans sucre) donne de la profondeur au chili, sans goût de chocolat. Se congèle.' where slug = 'chili-de-haricots-noirs-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Les burritos se congèlent bien, enveloppés un par un (sans salade ni avocat). Réchauffer au four.' where slug = 'burritos-vegetariens-riz-haricots-noirs-et-mais' and is_seed and tips is null;
update recipes set tips = 'Le lendemain, réchauffer à la poêle plutôt qu’au micro-ondes.' where slug = 'quesadillas-aux-haricots-rouges-et-cheddar-salade-de-chou' and is_seed and tips is null;
update recipes set tips = 'Se prépare à l’avance et se réchauffe très bien.' where slug = 'enchiladas-aux-haricots-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Griller les légumes avant évite une pizza détrempée.' where slug = 'pizza-aux-legumes-grilles-et-chevre' and is_seed and tips is null;
update recipes set tips = 'Pizza façon tartiflette, réconfortante en hiver.' where slug = 'pizza-blanche-aux-pommes-de-terre-romarin-et-reblochon' and is_seed and tips is null;
update recipes set tips = 'La moutarde et les œufs sous les légumes empêchent la pâte de détremper.' where slug = 'tarte-fine-feuilletee-aux-legumes-rotis-et-feta' and is_seed and tips is null;
update recipes set tips = '6 galettes pour 4 portions. Le lendemain, réchauffer à la poêle à couvert.' where slug = 'galettes-de-sarrasin-champignons-epinards-et-oeuf' and is_seed and tips is null;
update recipes set tips = 'Version plus équilibrée du mac and cheese, avec des légumes et des pâtes complètes.' where slug = 'gratin-de-pates-completes-au-chou-fleur-et-cheddar' and is_seed and tips is null;
update recipes set tips = 'La bolognaise de lentilles se fait en double : une moitié pour les lasagnes, l’autre congelée pour des spaghetti.' where slug = 'lasagnes-a-la-bolognaise-de-lentilles' and is_seed and tips is null;
update recipes set tips = 'Plat paysan italien, très rassasiant. Il épaissit en refroidissant : ajouter de l’eau en réchauffant.' where slug = 'pasta-e-fagioli-pates-aux-haricots-blancs-et-romarin' and is_seed and tips is null;
update recipes set tips = 'Le pesto se garde 3 jours au frigo, couvert d’un film d’huile.' where slug = 'pates-au-pesto-de-roquette-et-noix-brocoli' and is_seed and tips is null;
update recipes set tips = 'Plat crémeux, prêt en 30 min. L’œuf apporte les protéines.' where slug = 'orzo-cremeux-aux-champignons-et-petits-pois' and is_seed and tips is null;
update recipes set tips = 'Le potimarron n’a pas besoin d’être épluché.' where slug = 'gnocchis-au-potimarron-noix-et-romarin' and is_seed and tips is null;
update recipes set tips = 'Les pois chiches rôtis et le fromage font de la soupe un repas complet. Le velouté se congèle.' where slug = 'veloute-de-potimarron-pois-chiches-rotis-et-tartines-au-fromage' and is_seed and tips is null;
update recipes set tips = 'La patience sur les oignons est le secret. Sans bols allant au four, gratiner les tartines à part.' where slug = 'soupe-a-l-oignon-gratinee-au-comte' and is_seed and tips is null;
update recipes set tips = 'Soupe complète traditionnelle du ramadan, servie avec des dattes. Se congèle.' where slug = 'harira-soupe-marocaine-aux-lentilles-et-pois-chiches' and is_seed and tips is null;
update recipes set tips = 'Un bouillon léger mais complet. Nouilles et bouillon séparés pour le lendemain.' where slug = 'soupe-miso-aux-soba-et-tofu' and is_seed and tips is null;
update recipes set tips = 'Soupe paysanne du Sud-Ouest. Encore meilleure le lendemain ; se congèle.' where slug = 'garbure-vegetarienne-soupe-de-chou-et-haricots' and is_seed and tips is null;
update recipes set tips = 'Les lentilles assaisonnées tièdes absorbent mieux la vinaigrette.' where slug = 'salade-de-lentilles-betterave-et-chevre' and is_seed and tips is null;
update recipes set tips = 'Le taboulé est meilleur après quelques heures au frigo.' where slug = 'taboule-de-boulgour-aux-pois-chiches-et-feta' and is_seed and tips is null;
update recipes set tips = 'Riz complet et haricots associent céréale et légumineuse : protéines complètes.' where slug = 'salade-de-riz-complet-haricots-noirs-mais-et-avocat' and is_seed and tips is null;
update recipes set tips = 'Toutes les saveurs de la salade grecque, en plat complet.' where slug = 'salade-grecque-d-orzo-aux-pois-chiches' and is_seed and tips is null;
update recipes set tips = 'Salade de printemps, quand les asperges sont de saison (avril à juin).' where slug = 'salade-d-epeautre-asperges-feves-et-oeuf-mollet' and is_seed and tips is null;
update recipes set tips = 'Se mange tiède ou froid. Le sarrasin est sans gluten et riche en fibres.' where slug = 'salade-tiede-de-sarrasin-champignons-rotis-et-noix' and is_seed and tips is null;
update recipes set tips = 'Recette toscane anti-gaspi pour le pain rassis. Faite le matin, elle est parfaite le midi.' where slug = 'panzanella-aux-haricots-blancs-et-tomates' and is_seed and tips is null;
update recipes set tips = 'Se mange tiède ou froid. La sauce se garde 4 jours.' where slug = 'bowl-de-riz-complet-tofu-marine-et-sauce-cacahuete' and is_seed and tips is null;
update recipes set tips = 'Plat indien (egg curry) très économique et riche en protéines.' where slug = 'curry-d-oeufs-durs-au-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Bien presser les légumes râpés : c’est ce qui rend les galettes croustillantes.' where slug = 'rosti-de-legumes-oeufs-au-plat-et-salade' and is_seed and tips is null;
update recipes set tips = 'Sans gluten et riches en protéines végétales. Se réchauffent à la poêle.' where slug = 'pancakes-de-pois-chiche-aux-legumes-sauce-soja-nature' and is_seed and tips is null;
update recipes set tips = 'Les galettes se congèlent crues, séparées par du papier cuisson. Choisir des pains sans lait.' where slug = 'burgers-de-haricots-noirs-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Les lentilles corail fondent et lient la farce.' where slug = 'aubergines-farcies-aux-lentilles-et-feta' and is_seed and tips is null;
update recipes set tips = 'Un demi-potimarron par portion. Spectaculaire et facile.' where slug = 'potimarron-farci-au-boulgour-champignons-et-noix' and is_seed and tips is null;
update recipes set tips = 'Les blettes se remplacent par des épinards.' where slug = 'gratin-de-blettes-pommes-de-terre-et-comte' and is_seed and tips is null;
update recipes set tips = 'Les champignons remplacent les lardons. Plat riche : une grosse salade à côté.' where slug = 'tartiflette-aux-champignons' and is_seed and tips is null;
update recipes set tips = 'Plat libanais très économique. Les oignons croustillants font tout : ne pas les presser.' where slug = 'mujaddara-lentilles-boulgour-et-oignons-frits' and is_seed and tips is null;
update recipes set tips = 'Ne pas remuer le riz pendant la cuisson : il reste en grains séparés.' where slug = 'biryani-de-legumes-aux-cajous' and is_seed and tips is null;
update recipes set tips = 'Ne pas remuer le riz : une croûte légèrement grillée au fond (le socarrat) est recherchée.' where slug = 'paella-vegetarienne-aux-haricots-et-petits-pois' and is_seed and tips is null;
update recipes set tips = 'Dorés à la poêle, les choux de Bruxelles perdent leur amertume.' where slug = 'pates-completes-aux-choux-de-bruxelles-noix-et-parmesan' and is_seed and tips is null;
update recipes set tips = 'Plat de printemps. Hors saison, remplacer les asperges par des courgettes.' where slug = 'pates-aux-asperges-petits-pois-et-citron' and is_seed and tips is null;
update recipes set tips = 'Le tempeh se remplace par du tofu ferme.' where slug = 'wok-de-tempeh-chou-chinois-et-cajous' and is_seed and tips is null;
update recipes set tips = 'La raclette sans appareil. Version végétarienne : les œufs remplacent la charcuterie.' where slug = 'pommes-de-terre-a-la-raclette-au-four-salade-de-chou' and is_seed and tips is null;
update recipes set tips = 'Les lentilles en boîte, déjà cuites, permettent un plat de légumineuses en 25 min. Pour la boîte à lunch, émietter le saumon dans les lentilles : c’est aussi bon froid que réchauffé.' where slug = 'saumon-poele-lentilles-tiedes-a-la-moutarde-et-epinards' and is_seed and tips is null;
update recipes set tips = 'La truite est un poisson gras (oméga-3), moins chère que le saumon. Le taboulé est meilleur après 1 h au frais : en préparer la veille pour les boîtes à lunch.' where slug = 'truite-poelee-taboule-de-boulgour-aux-herbes' and is_seed and tips is null;
update recipes set tips = 'Le maquereau frais cuit en 4 min. Retirer les arêtes centrales avec une pince à épiler ou en incisant de part et d’autre. En boîte à lunch, mettre la roquette à part.' where slug = 'filets-de-maquereau-grilles-salade-tiede-de-pois-chiches-au-cumin' and is_seed and tips is null;
update recipes set tips = 'Les sardines en boîte apportent oméga-3 et calcium (avec les arêtes, très tendres). Ajuster la harissa selon les goûts : 1 cc pique peu.' where slug = 'couscous-express-aux-sardines-pois-chiches-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Les edamame (fèves de soja) se trouvent au rayon surgelés : ils ajoutent fibres et protéines. Le miel caramélise vite : baisser le feu dès que la sauce épaissit.' where slug = 'saumon-laque-soja-miel-riz-brocoli-et-edamame' and is_seed and tips is null;
update recipes set tips = 'L’écrasé de haricots blancs remplace la purée : plus de fibres, plus de protéines, et prêt en 5 min.' where slug = 'cabillaud-poele-ecrase-de-haricots-blancs-a-l-ail-et-haricots-verts' and is_seed and tips is null;
update recipes set tips = 'Le lieu noir peut cuire directement surgelé : compter alors 8 min. Se garde 3 jours au réfrigérateur et se réchauffe très bien.' where slug = 'curry-express-de-lieu-noir-aux-lentilles-corail-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, couper l’avocat au dernier moment et l’arroser de citron vert pour qu’il ne noircisse pas.' where slug = 'bol-mexicain-aux-crevettes-haricots-noirs-et-mais' and is_seed and tips is null;
update recipes set tips = 'Un bol de placard : maquereau en boîte et edamame surgelés. Le chou rouge émincé se garde 3 jours au frais, prêt pour les bols suivants.' where slug = 'bol-de-riz-au-maquereau-chou-rouge-edamame-et-avocat' and is_seed and tips is null;
update recipes set tips = 'Une soupe complète : poisson, légumes et pommes de terre dans le même bol. Se réchauffe doucement, sans bouillir, pour que le poisson reste moelleux.' where slug = 'soupe-repas-de-poisson-au-fenouil-et-pommes-de-terre' and is_seed and tips is null;
update recipes set tips = 'Le fenouil émincé finement cuit en même temps que le poisson. Pour la boîte à lunch, verser le jus de la papillote sur le boulgour.' where slug = 'papillotes-de-truite-au-fenouil-et-a-l-orange-boulgour' and is_seed and tips is null;
update recipes set tips = 'Les soba (nouilles de sarrasin) apportent plus de fibres que les nouilles de blé. Rincées à l’eau froide, elles ne collent pas, même le lendemain.' where slug = 'nouilles-soba-au-saumon-edamame-et-brocoli' and is_seed and tips is null;
update recipes set tips = 'Zéro cuisson. La salade gagne en goût après 1 h au frais : idéale pour la boîte à lunch du lendemain.' where slug = 'salade-de-lentilles-au-thon-carottes-et-pomme' and is_seed and tips is null;
update recipes set tips = 'La pâte de curry vert varie beaucoup en force selon les marques : commencer par 1 cs et goûter.' where slug = 'curry-vert-de-crevettes-courgettes-et-nouilles-de-riz' and is_seed and tips is null;
update recipes set tips = 'Inspiré des « garbanzos con espinacas » andalous. Le cabillaud ou le lieu noir conviennent aussi.' where slug = 'merlu-a-la-tomate-et-aux-pois-chiches-a-l-espagnole' and is_seed and tips is null;
update recipes set tips = 'Le saumon fumé est déjà salé : ne pas saler. Pour emporter, plier les galettes en quatre sans œuf et les réchauffer à la poêle.' where slug = 'galettes-de-sarrasin-au-saumon-fume-epinards-et-oeuf' and is_seed and tips is null;
update recipes set tips = 'Le dahl épaissit en refroidissant : au réchauffage, détendre avec un peu d’eau. Se congèle très bien en portions.' where slug = 'dahl-express-de-lentilles-corail-aux-epinards-et-lait-de-coco' and is_seed and tips is null;
update recipes set tips = 'Les carottes râpées remplacent la viande hachée en texture et adoucissent la sauce. Encore meilleur le lendemain.' where slug = 'chili-sin-carne-express-aux-haricots-rouges-et-mais' and is_seed and tips is null;
update recipes set tips = 'Le tahini (purée de sésame) épaissit d’abord au contact du citron, puis se détend avec l’eau : c’est normal. Sauce à part dans la boîte à lunch.' where slug = 'bol-de-boulgour-pois-chiches-poeles-courgettes-et-sauce-tahini' and is_seed and tips is null;
update recipes set tips = 'Faire dorer le chou-fleur avant de le mijoter lui donne un goût de noisette. Se garde 4 jours au réfrigérateur.' where slug = 'curry-de-pois-chiches-et-chou-fleur' and is_seed and tips is null;
update recipes set tips = 'Retourner la quesadilla à l’aide d’une assiette. Elles se réchauffent à la poêle à sec, 2 min par face, pour rester croustillantes.' where slug = 'quesadillas-aux-haricots-noirs-mais-et-cheddar' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, cuire les œufs un peu plus longtemps (jaune pris). Les pois chiches rendent le plat plus complet qu’une shakshuka classique.' where slug = 'shakshuka-aux-pois-chiches-et-epinards' and is_seed and tips is null;
update recipes set tips = 'La betterave colore tout en rose : pour une jolie présentation, l’ajouter au dernier moment. Roquette à part dans la boîte à lunch.' where slug = 'salade-de-lentilles-betterave-feta-et-noix' and is_seed and tips is null;
update recipes set tips = 'Les pâtes gonflent en attendant : pour les boîtes à lunch, ajouter un peu d’eau au réchauffage.' where slug = 'minestrone-express-aux-haricots-blancs-et-pesto' and is_seed and tips is null;
update recipes set tips = 'Presser le tofu entre deux torchons 10 min avant de le cuire : il dore mieux et absorbe la sauce.' where slug = 'nouilles-sautees-au-tofu-edamame-et-sauce-cacahuete' and is_seed and tips is null;
update recipes set tips = 'Les pâtes complètes apportent deux fois plus de fibres. Ne pas jeter les tiges du brocoli : elles sont tendres une fois épluchées.' where slug = 'pates-completes-au-brocoli-pois-chiches-et-parmesan' and is_seed and tips is null;
update recipes set tips = 'Couper les légumes racines petits, c’est ce qui permet un couscous en 30 min. Bouillon à part dans la boîte à lunch pour que la semoule reste légère.' where slug = 'couscous-express-aux-pois-chiches-et-legumes' and is_seed and tips is null;
update recipes set tips = 'Le tempeh (soja fermenté) est plus riche en fibres et en protéines que le tofu. Le sarrasin en grains a un goût de noisette ; on le trouve au rayon riz ou bio.' where slug = 'bol-de-sarrasin-tempeh-caramelise-et-legumes-croquants' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, cuire les œufs 9 min (durs). Version « baked beans » maison, bien moins sucrée que la conserve.' where slug = 'haricots-blancs-a-la-tomate-et-aux-epinards-oeufs-mollets' and is_seed and tips is null;
update recipes set tips = 'Les lentilles corail épaississent le velouté et le rendent rassasiant. Se congèle en portions.' where slug = 'veloute-de-lentilles-corail-et-carottes-tartines-au-comte' and is_seed and tips is null;
update recipes set tips = 'Les gnocchis poêlés directement sont bien meilleurs que bouillis. Les petits pois apportent fibres et protéines.' where slug = 'gnocchis-poeles-aux-petits-pois-courgettes-et-pesto' and is_seed and tips is null;
update recipes set tips = 'Le secret du riz sauté : un riz froid et sec, sinon il colle. Pratique pour finir un reste de riz.' where slug = 'riz-saute-aux-oeufs-edamame-et-petits-pois' and is_seed and tips is null;
update recipes set tips = 'Les pois chiches permettent de mettre moins de viande sans perdre en protéines. Se garde 3 jours et se congèle.' where slug = 'poulet-au-curry-express-pois-chiches-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Un plat complet dans une seule sauteuse. Les haricots rouges remplacent une partie de la viande : plus de fibres, moins de gras.' where slug = 'poelee-de-boeuf-hache-haricots-rouges-et-patate-douce' and is_seed and tips is null;
update recipes set tips = 'Avoir les mains mouillées pour former les boulettes : la viande ne colle pas. Les keftas se mangent aussi froides.' where slug = 'keftas-d-agneau-semoule-complete-et-salade-concombre-menthe' and is_seed and tips is null;
update recipes set tips = 'Saisir le poulet et les légumes séparément pour qu’ils dorent au lieu de bouillir.' where slug = 'poulet-saute-au-brocoli-edamame-et-cajou' and is_seed and tips is null;
update recipes set tips = 'La crème de riz remplace la crème : la sauce reste onctueuse sans lactose.' where slug = 'dinde-a-la-moutarde-lentilles-et-carottes' and is_seed and tips is null;
update recipes set tips = 'Le repos de la viande après cuisson garde le jus à l’intérieur. Pour la boîte à lunch, trancher finement et réchauffer très peu.' where slug = 'pave-de-boeuf-poelee-de-flageolets-haricots-verts-et-champignons' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, emporter la garniture à part et rouler les tortillas au moment du repas.' where slug = 'fajitas-de-poulet-aux-haricots-noirs' and is_seed and tips is null;
update recipes set tips = 'Le paprika fumé donne un goût de chorizo sans charcuterie. Se réchauffe très bien.' where slug = 'porc-au-paprika-haricots-blancs-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Le boulgour aux légumes se mange chaud ou froid : parfait pour la boîte à lunch.' where slug = 'poulet-citron-thym-boulgour-aux-legumes-et-pois-chiches' and is_seed and tips is null;
update recipes set tips = 'Inspiré du « pad kra pao » thaï. Le basilic se met hors du feu pour garder son parfum.' where slug = 'boeuf-hache-au-basilic-thai-haricots-verts-et-riz' and is_seed and tips is null;
update recipes set tips = 'Pour la boîte à lunch, garder les nouilles à part et les ajouter au bouillon réchauffé.' where slug = 'soupe-de-nouilles-au-poulet-facon-pho' and is_seed and tips is null;
update recipes set tips = 'L’huile des tomates séchées peut remplacer l’huile d’olive pour plus de goût.' where slug = 'poulet-cremeux-aux-haricots-blancs-tomates-sechees-et-epinards' and is_seed and tips is null;
update recipes set tips = 'Un peu d’agneau suffit : les lentilles corail apportent le reste des protéines. Se congèle.' where slug = 'agneau-hache-aux-lentilles-corail-et-legumes-a-la-marocaine' and is_seed and tips is null;
update recipes set tips = 'Se prépare la veille : le boulgour absorbe la vinaigrette sans ramollir.' where slug = 'salade-repas-de-poulet-boulgour-pois-chiches-et-crudites' and is_seed and tips is null;

commit;
