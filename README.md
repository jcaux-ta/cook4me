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
| 4 | Générateur du menu de la semaine (règles v1, budget au paquet, invités, gâteau) | ✅ |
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
npm test           # arrondis, coûts, lecture de texte collé, contrôle de la base de recettes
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
que chaque fiche a une famille, un féculent et des saisons connus, puis les restrictions (pas de poivron, truffe, abats, quinoa, risotto ni endives ;
pas de lactose hors fromages, lait sans lactose et crème de riz) puis régénère
`src/seed/seed.json` et `supabase/seed.sql`.

## Règles de calcul

- **Portions** : pièces à l’unité supérieure (au demi si la fiche prévoit un demi), grammes et millilitres
  à 5 g près jusqu’à 50, à 10 g près au-delà, cuillères à la demi-cuillère, sel et épices en `ratio^0,8`.
  Les temps ne changent pas ; une note signale quand il faut un plat plus grand.
- **Coût d’une fiche** : quantités × prix moyens (€/kg, €/L, €/pièce) × coefficient du magasin.
  Les produits de base (huile, épices…) sont affichés à part. L’arrondi au paquet entier se fera au niveau
  de la semaine (étape 5), grâce à `pack_size` sur chaque ingrédient.

## Mettre à jour une base existante

Les fichiers `supabase/mise-a-jour-N.sql` se collent en entier dans SQL Editor : ils ajoutent les colonnes
manquantes, retirent les recettes de départ supprimées et ajoutent les nouvelles, sans toucher à vos likes ni à vos fiches.

`mise-a-jour-6.sql` ajoute les valeurs nutritionnelles, les nouveaux ingrédients, 153 nouvelles fiches et les astuces.
Il réécrit aussi en plus détaillé les 102 fiches de départ d’origine **que vous n’avez jamais modifiées** (vos prix, likes et fiches
modifiées restent tels quels).

`mise-a-jour-7.sql` (après la 6) ajoute 46 recettes rapides de 30 min au plus, préparation et cuisson comprises,
pensées pour la limite de temps des dîners de semaine : riches en légumes, en légumineuses et en poisson, sans charcuterie.
