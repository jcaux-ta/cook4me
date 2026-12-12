-- Mise à jour 3 : appareils de cuisine
-- Chaque recette indique les appareils dont elle a besoin (four, mixeur…).
-- Les réglages gardent la liste de ce que vous avez (clé « equipment ») : le menu ne propose que ce qui est faisable.
alter table recipes add column if not exists equipment text[] not null default '{}';
