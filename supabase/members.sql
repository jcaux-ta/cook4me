-- À adapter : vos deux e-mails (ceux des comptes créés dans Authentication > Users).
insert into members (email, display_name) values
  ('email-de-jordan@exemple.fr', 'Jordan'),
  ('email-de-ta-copine@exemple.fr', 'Ta copine')
on conflict (email) do nothing;
