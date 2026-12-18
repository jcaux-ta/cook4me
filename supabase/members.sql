-- À adapter : vos deux e-mails (ceux des comptes créés dans Authentication > Users).
-- Ils forment le premier foyer. Pour un autre foyer, voir nouveau-foyer.sql.
insert into members (email, display_name, household_id) values
  ('jordan.caux@gmail.com', 'Big J', (select id from households order by created_at limit 1)),
  ('k.wchr@yahoo.fr', 'Lil K', (select id from households order by created_at limit 1))
on conflict (email) do nothing;
