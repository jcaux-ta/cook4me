-- Ajouter un autre foyer (des amis, la famille…) : ils ont leurs propres menus, frigo, courses,
-- réglages et likes, et voient les plats ajoutés par tous les foyers (sauf ceux qui contiennent
-- un aliment qu'ils évitent).
-- 1. Créer leurs comptes dans Authentication > Users (« Auto Confirm User » coché).
-- 2. Adapter le nom du foyer et les e-mails ci-dessous, puis Run dans SQL Editor.

with foyer as (
  insert into households (name) values ('Foyer de Camille') returning id
)
insert into members (email, display_name, household_id)
select v.email, v.display_name, foyer.id from foyer, (values
  ('camille@example.com', 'Camille'),
  ('sam@example.com', 'Sam')
) as v(email, display_name)
on conflict (email) do update set household_id = excluded.household_id;
