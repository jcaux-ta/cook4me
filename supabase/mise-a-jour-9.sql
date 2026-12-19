-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.
-- (Appliquée automatiquement à la fusion dans main.)

-- Mise à jour 9 : « Spécialité végétale au soja nature » devient « Yaourt au soja nature »,
-- le nom que tout le monde emploie (c'est le yaourt au soja du rayon frais, ex. Sojasun ou Alpro).
-- Le nom n'est changé que s'il n'a pas été modifié à la main.
update ingredients
set name = 'Yaourt au soja nature', updated_at = now()
where id = 'soja-nature' and name = 'Spécialité végétale au soja nature';

-- Même chose dans les étapes et astuces des fiches de départ (les fiches créées par un foyer ne sont pas touchées).
update recipes
set steps = replace(replace(replace(steps::text,
      'la spécialité au soja', 'le yaourt au soja'),
      'spécialité au soja', 'yaourt au soja'),
      'yaourt au soja mélangée', 'yaourt au soja mélangé')::jsonb
where is_seed and steps::text like '%spécialité au soja%';

update recipes
set tips = replace(tips, 'spécialité au soja', 'yaourt au soja')
where is_seed and tips like '%spécialité au soja%';
