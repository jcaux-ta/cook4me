# cook4me

Web app (PWA) pour deux : fiches recettes, menus de la semaine, frigo et liste de courses.
Installable sur iPhone depuis Safari (Partager → « Sur l’écran d’accueil »). Tout est gratuit :
Supabase (offre gratuite) pour les données partagées, Vercel pour l’hébergement.

## Avancement

| Étape | Contenu | État |
|---|---|---|
| 1 | Fiches recettes, likes et épingles, coût estimé, sélecteur de portions, ajout à la main ou par texte collé | ✅ |
| 2 | Onglet Gâteaux | schéma prêt (`recipes.kind = 'gateau'`) |
| 3 | Frigo | table `pantry_items` prête |
| 4 | Générateur du menu de la semaine | tables `menus`, `menu_days` prêtes |
| 5 | Liste de courses et budget | tables `shopping_items`, `receipts` prêtes |
| 6 | Widget Scriptable, installation | à faire |

## Lancer en local

```bash
npm install
npm run dev        # sans clés Supabase : « mode démo », données sur l’appareil
npm test           # arrondis, coûts, lecture de texte collé, contrôle de la base de recettes
npm run build
```

Pour se brancher sur Supabase, copier `.env.example` en `.env.local` et y mettre l’URL du projet
et la clé **publique** (publishable ou anon). La clé secrète / service_role ne va jamais dans l’app.

## Base Supabase

1. `supabase/schema.sql` : tables, sécurité (seuls les e-mails de `members` voient les données), bucket photos.
2. `supabase/seed.sql` : 139 ingrédients avec prix et formats d’achat, 101 recettes de départ.
3. `supabase/members.sql` : vos deux e-mails (à adapter).

Les trois fichiers se relancent sans créer de doublons.

## Données de départ

Les recettes sont écrites dans `data/recipes-*.mjs` et les ingrédients dans `data/ingredients.mjs`.
`npm run seed` vérifie les restrictions (pas de poivron, paprika, chorizo, truffe ni abats ;
pas de lactose hors fromages, lait sans lactose et crème de riz) puis régénère
`src/seed/seed.json` et `supabase/seed.sql`.

## Règles de calcul

- **Portions** : pièces à l’unité supérieure (au demi si la fiche prévoit un demi), grammes et millilitres
  à 5 g près jusqu’à 50, à 10 g près au-delà, cuillères à la demi-cuillère, sel et épices en `ratio^0,8`.
  Les temps ne changent pas ; une note signale quand il faut un plat plus grand.
- **Coût d’une fiche** : quantités × prix moyens (€/kg, €/L, €/pièce) × coefficient du magasin.
  Les produits de base (huile, épices…) sont affichés à part. L’arrondi au paquet entier se fera au niveau
  de la semaine (étape 5), grâce à `pack_size` sur chaque ingrédient.
