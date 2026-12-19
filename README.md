# cook4me

Web app (PWA) pour deux : fiches recettes, menus de la semaine, frigo et liste de courses.
Installable sur iPhone depuis Safari (Partager → « Sur l’écran d’accueil »). Tout est gratuit :
Supabase (offre gratuite) pour les données partagées, Vercel pour l’hébergement.

## Avancement

| Étape | Contenu | État |
|---|---|---|
| 1 | Fiches recettes, likes et épingles, coût estimé, sélecteur de portions, ajout à la main ou par texte collé | ✅ |
| 2 | Onglet Gâteaux : fiches à remplir, likes, sélecteur de parts | ✅ |
| 3 | Frigo (frigo, placard, congélateur) | ✅ |
| 4 | Générateur du menu de la semaine : algorithme v2 (kcal par personne, repères ANSES et PNNS, diversité, aliments évités), budget au paquet, invités, gâteau | ✅ |
| 5 | Liste de courses par rayon, hors menu, ticket de caisse → coefficient de prix, restes de paquets au frigo | ✅ |
| 6 | Widget Scriptable « menu du jour » (public/scriptable/cook4me-widget.js) et guide d’installation dans Réglages | ✅ |

## Synchronisation entre les deux téléphones

Chaque modification (menu, courses, frigo, recettes, réglages) envoie un signal sur un canal Supabase Realtime
(`src/lib/live.ts`, broadcast : rien à régler dans la base). L’autre téléphone, app ouverte, se met à jour aussitôt.
En secours, le menu se relit toutes les 20 s et la liste de courses toutes les 15 s quand l’écran est affiché,
et tout se relit au retour sur l’app.

## Lancer en local

```bash
npm install
npm run dev                # branché sur le projet Supabase du foyer
VITE_DEMO=1 npm run dev    # « mode démo » : données sur l’appareil, sans compte
npm test           # arrondis, coûts, texte collé, base de recettes, algorithme de menus (règles, kcal, repères, diversité)
npm run build
```

L’URL du projet Supabase et sa clé **publishable** sont dans `src/lib/store.ts` (elles sont faites pour être
publiques ; la sécurité vient des règles d’accès). Pour un autre projet, les surcharger dans `.env.local`
(voir `.env.example`). La clé secrète / service_role ne va jamais dans l’app.

## Mise en ligne (Vercel, gratuit)

Importer le dépôt sur vercel.com/new : Vercel détecte Vite, rien à régler. Chaque push sur `main` redéploie.

## Base Supabase

1. `supabase/schema.sql` : tables, foyers, sécurité (seuls les e-mails de `members` voient les données), bucket photos.
2. `supabase/seed.sql` : ingrédients avec prix, formats d’achat et valeurs nutritionnelles, 301 recettes de départ (dont 82 prêtes en 30 min ou moins).
3. `supabase/members.sql` : vos deux e-mails (à adapter), qui forment le premier foyer.
4. `supabase/nouveau-foyer.sql` : pour chaque autre foyer (amis, famille), au besoin.

Les fichiers se relancent sans créer de doublons.

## Plusieurs foyers, plats partagés

Chaque compte appartient à un foyer (`households`). Menus, frigo, courses, tickets, réglages, likes,
épingles, « bof », masquées et notes perso sont propres au foyer (colonne `household_id`, table
`recipe_flags`). Les plats ajoutés par un foyer apparaissent chez tous les autres (icône 🌍), sauf chez
ceux qui évitent l’un de leurs ingrédients (réglage `avoided_foods`, voir `src/lib/avoid.ts` et
`src/lib/sharing.ts`). Les gâteaux restent privés. Seul le foyer qui a ajouté un plat peut le modifier
ou le supprimer ; les autres peuvent y mettre leurs notes. Les recettes de départ ne sont modifiables que
par le premier foyer (`households.edits_library`). Le catalogue d’ingrédients et ses prix sont communs.

## Données de départ

Les recettes sont écrites dans `data/recipes-*.mjs` (étapes détaillées, astuces et conservation dans `tips`),
les ingrédients dans `data/ingredients.mjs` et leurs valeurs nutritionnelles dans `data/nutrition.mjs`
(table Ciqual : kcal, protéines, glucides, lipides, fibres pour 100 g ou 100 ml, poids d’une pièce, groupe d’aliments).
`npm run seed` vérifie que chaque ingrédient a ses valeurs nutritionnelles (et que les kcal collent aux macros),
que les quantités par part restent plausibles (viande ou poisson, féculents secs, légumineuses, huile, fromage, sel, épices, et 350 à 1 100 kcal par part),
que chaque fiche a une famille, un féculent et des saisons connus, puis les restrictions (pas de poivron, truffe, abats, quinoa, risotto ni endives ;
pas de lactose hors fromages, lait sans lactose et crème de riz) puis régénère
`src/seed/seed.json` et `supabase/seed.sql`.

## Algorithme de menus (v2)

Le menu de la semaine est un problème d’optimisation : parmi les 301 fiches (plus celles du foyer), choisir les
7 plats du soir (chacun fait aussi le déjeuner du lendemain) qui respectent au mieux, **tous ensemble**, une liste
de règles pondérées. Le code est dans `src/lib/planner/`.

**Ce qui est visé**

- **Énergie précise pour chacun.** Dans Réglages, chaque personne indique ses kcal par jour (ou les estime :
  formule de Mifflin-St Jeor × niveau d’activité). Le déjeuner et le dîner en couvrent une part réglable (65 % par
  défaut, le reste pour le petit-déjeuner et les en-cas). Chaque plat reçoit un facteur de portion (de ×0,6 à ×2)
  calculé sur ses valeurs Ciqual **après arrondi des quantités affichées**, puis chacun se sert selon ses besoins.
  Les invités comptent pour 2 100 kcal par jour.
- **Repères ANSES et PNNS**, par personne sur la semaine : protéines 14 à 26 %, glucides 38 à 52 %, lipides 28 à 40 %
  de l’énergie ; fibres 30 g par jour (14 g pour 1 000 kcal, au moins 25 g, pour les petits besoins) ; 150 g de
  légumes par repas ; 20 g de protéines par repas ; poisson 2 fois dont 1 gras ; légumes secs au moins 2 fois ;
  viande hors volaille 500 g cuits au plus ; charcuterie 150 g au plus ; céréales complètes encouragées.
- **Diversité** : nombre de végétaux différents (légumes, fruits, légumineuses, céréales, fruits à coque…),
  sources de protéines (espèce et classe : viande rouge, volaille, poisson, œuf, légumineuse…), féculents,
  cuisines (française, italienne, indienne, mexicaine…), familles de plats ; jamais deux plats de même famille,
  même classe de protéine ou même féculent à la suite ; plats récents écartés pendant plusieurs semaines.
- **Préférences et contraintes** : aliments évités (groupes comme porc, gluten, fruits à coque, ou ingrédients
  précis), plats épinglés et jours verrouillés, répartition viande / poisson / végétarien, temps de préparation
  en semaine, appareils, saison, likes, frigo (produits à finir avant leur date).
- **Budget** : le plafond n’est jamais dépassé. L’objectif est tenu dès qu’une semaine équilibrée y tient : chaque
  euro au-dessus pèse plus lourd qu’un végétal, un féculent ou une cuisine de plus, mais moins qu’un repère du bilan.
  Quand l’objectif est trop serré pour l’équilibre (pour deux à 2 500 et 1 900 kcal, en dessous de 80 à 85 € environ),
  le menu le dépasse le moins possible.

**Comment** : construction gloutonne aléatoire, puis recuit simulé (remplacer un plat, échanger deux jours) et
finition locale, avec 3 départs différents ; environ 18 000 menus évalués en 60 ms. Les règles forment des paliers :
plafond du budget, puis repères du bilan, puis objectif de budget et plats des dernières semaines, puis le confort
(variété au-delà des repères, cuisines, saison, préférences). Le coût est recalculé exactement (paquets entiers,
frigo déduit) et, si le plafond est dépassé, la recherche repart avec une contrainte plus serrée, quitte à manquer
un repère. « Autre » sur un jour ne change que ce jour, et ne repropose pas un plat déjà montré pour ce jour (les plats proches, même protéine ou même famille, reculent aussi). « Choisir » range les plats par catégorie (viande, poisson, végétarien) avec des filtres. Le **bilan de la semaine**, sous le menu, montre les kcal de
chacun, la répartition des macros, chaque repère (✓ ou à surveiller, avec les chiffres) et la diversité.

**v1 contre v2** (30 semaines tirées au hasard, 301 fiches, foyer de 2 personnes à 2 500 et 1 900 kcal, budget 90 €
visé, 110 € au plus) :

| | v1 | v2 |
|---|---|---|
| Écart moyen aux kcal visées | 17,1 % | 0,8 % |
| Jours à ± 5 % des kcal visées | 14 % | 100 % |
| Semaines dans les repères de macros | 90 % | 100 % |
| Semaines avec assez de fibres | 73 % | 100 % |
| Semaines avec 2 poissons dont 1 gras | 43 % | 100 % |
| Semaines sous 150 g de charcuterie | 57 % | 100 % |
| Semaines qui respectent **tous** les repères à la fois | 10 % | 100 % |
| Végétaux différents par semaine | 20,5 | 19,3 |
| Sources de protéines différentes | 6,2 | 6,9 |
| Cuisines différentes | 4,9 | 5,6 |
| Féculents différents | 5,4 | 5,0 |
| Même féculent deux jours de suite (par semaine) | 0,6 | 0 |
| Coût moyen de la semaine | 101,6 € | 89,2 € |
| Semaines au-dessus de l’objectif de 90 € | 100 % | 0 % |
| Plats différents sur 8 semaines (sur 56) | 47,3 | 50,0 |

Les profils testés (sans poisson, végétarien, sans porc ni gluten, solo à 3 200 kcal, famille de 4, petits besoins,
30 minutes au plus en semaine) gardent aussi tous les repères, sur 10 semaines chacun. Seul un plafond de 65 € pour
deux oblige à des compromis, que le bilan signale : il ne suffit pas pour deux repas de poisson par semaine.

**Objectif de budget** (avant → après le réglage des paliers ; 3 suites de 8 semaines par foyer, avec l’historique) :

| Foyer, objectif / plafond | Coût moyen | Semaines au-dessus de l’objectif | Semaines avec tous les repères |
|---|---|---|---|
| 2 personnes (2 500 et 1 900 kcal), 100 / 120 € | 108,0 → 99,0 € | 100 % → 0 % | 100 % → 100 % |
| 2 personnes, 90 / 110 € | 104,9 → 89,2 € | 100 % → 0 % | 100 % → 100 % |
| 2 personnes, 80 / 100 € | 98,0 → 82,2 € | 100 % → 54 % (4,50 € au-dessus en moyenne) | 88 % → 100 % |
| 2 personnes, 70 / 90 € (trop serré) | 89,2 → 81,5 € | 100 % → 100 % | 54 % → 100 % |
| 1 personne (2 000 kcal), 50 / 60 € | 59,2 → 57,2 € | 100 % → 100 % | 21 % → 100 % |
| Famille de 4, 160 / 190 € | 160,4 → 158,0 € | 46 % → 0 % | 100 % → 100 % |

En échange, à l’objectif de 100 € pour deux, un peu moins de variété au-delà des repères : 20,5 végétaux
différents par semaine au lieu de 22,6, 5,4 féculents au lieu de 5,9, 51 plats différents sur 8 semaines au lieu
de 54,7. Aucun plat des 4 dernières semaines ne revient, sauf avec un budget très serré.

Réglages enregistrés pour chaque foyer (table `settings`, sans migration) : `people` (prénom et kcal par jour), `menu_share`,
`adjust_portions`, `avoided_foods` (ids d’ingrédients ou `groupe:<id>`), `menu_mix`, `weekday_max_minutes`.

## Règles de calcul

- **Portions** : pièces à l’unité supérieure (au demi si la fiche prévoit un demi), grammes et millilitres
  à 5 g près jusqu’à 50, à 10 g près au-delà, cuillères à la demi-cuillère, sel et épices en `ratio^0,8`.
  Les grosses pièces (boîtes, rouleaux de pâte, chou…) s’arrondissent au quart, les moyennes (oignon, avocat…)
  au demi, pour que les kcal restent justes. Avec des besoins réglés, les quantités du menu sont ajustées
  (« ×1,07 ») et la fiche permet de revoir les quantités d’origine.
  Les temps ne changent pas ; une note signale quand il faut un plat plus grand.
- **Coût d’une fiche** : quantités × prix moyens (€/kg, €/L, €/pièce) × coefficient du magasin.
  Les produits de base (huile, épices…) sont affichés à part. L’arrondi au paquet entier se fera au niveau
  de la semaine (étape 5), grâce à `pack_size` sur chaque ingrédient.

## Mettre à jour une base existante

Les fichiers `supabase/mise-a-jour-N.sql` se collent en entier dans SQL Editor : ils ajoutent les colonnes
manquantes, retirent les recettes de départ supprimées et ajoutent les nouvelles, sans toucher à vos likes ni à vos fiches.

### Déploiement automatique des mises à jour

À chaque fusion dans `main`, la GitHub Action `.github/workflows/mises-a-jour-supabase.yml` applique les
nouveaux `supabase/mise-a-jour-N.sql`, dans l’ordre, et note chacun dans la table `deploiement.mises_a_jour`
(schéma non exposé à l’app). Une mise à jour déjà notée n’est jamais relancée. Pour en ajouter une : créer
`mise-a-jour-8.sql`, etc., et fusionner.

Réglage unique : le mot de passe de la base dans le secret GitHub `SUPABASE_DB_PASSWORD`
(Settings → Secrets and variables → Actions). On peut aussi lancer l’action à la main
(Actions → Mises à jour Supabase → Run workflow), avec l’option « seulement lister ».

`mise-a-jour-6.sql` ajoute les valeurs nutritionnelles, les nouveaux ingrédients, 153 nouvelles fiches et les astuces.
Il réécrit aussi en plus détaillé les 102 fiches de départ d’origine **que vous n’avez jamais modifiées** (vos prix, likes et fiches
modifiées restent tels quels).

`mise-a-jour-7.sql` (après la 6) ajoute 46 recettes rapides de 30 min au plus, préparation et cuisson comprises,
pensées pour la limite de temps des dîners de semaine : riches en légumes, en légumineuses et en poisson, sans charcuterie.

`mise-a-jour-8.sql` ajoute l’option « on mange dehors » d’un jour du menu (colonne `menu_days.skipped`).

`mise-a-jour-9.sql` renomme « Spécialité végétale au soja nature » en « Yaourt au soja nature », dans le catalogue et dans les fiches de départ.

`mise-a-jour-10.sql` fait des 21 plats les plus légers (moins de 480 kcal par part) des repas complets : plus de féculent, ou du pain ou du riz en plus, pour 510 à 620 kcal par part. Les fiches modifiées par le foyer ne sont pas touchées.
