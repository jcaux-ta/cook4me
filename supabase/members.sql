-- À adapter : vos deux e-mails (ceux des comptes créés dans Authentication > Users).
insert into members (email, display_name) values
  ('jordan.caux@gmail.com', 'Big J'),
  ('k.wchr@yahoo.fr', 'Lil K')
on conflict (email) do nothing;
