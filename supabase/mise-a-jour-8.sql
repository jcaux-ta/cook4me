-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.
-- (Appliquée automatiquement à la fusion dans main.)

-- Mise à jour 8 : sauter un repas du menu (restaurant, chez des amis…).
-- Le plat reste noté pour revenir si on annule, mais il ne compte plus dans la liste de courses,
-- le budget ni l'équilibre de la semaine, et il ne laisse pas de restes pour le lendemain midi.
alter table menu_days add column if not exists skipped boolean not null default false;

-- L'API Supabase relit le schéma pour voir la nouvelle colonne
notify pgrst, 'reload schema';
