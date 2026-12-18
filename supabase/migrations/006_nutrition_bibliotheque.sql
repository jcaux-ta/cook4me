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
