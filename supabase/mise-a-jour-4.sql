-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.

-- Mise à jour 4 : acheter au poids ce qui se compte en pièces (oignons, chou-fleur…)
-- Poids moyen d'une pièce, en grammes. Vide = la pièce s'achète à l'unité ou au paquet.
alter table ingredients add column if not exists piece_weight numeric;
