import type { Ingredient, Recipe } from './types'
import { normalizeText } from './foods'

// ---------------------------------------------------------------------------
// Profils de saveurs
// ---------------------------------------------------------------------------
// Pour varier les goûts sur la semaine, chaque recette reçoit un profil (Asie, Inde, Italie…),
// déduit de son titre, de sa famille et de ses ingrédients (épices, sauces, fromages…).
// Une recette ajoutée à la main est donc classée sans rien remplir de plus.

export type Flavor =
  | 'francaise' | 'mediterraneenne' | 'italienne' | 'espagnole' | 'orientale' | 'indienne'
  | 'asiatique' | 'mexicaine' | 'africaine' | 'antillaise' | 'americaine' | 'europe-centrale'

export const FLAVORS: Record<Flavor, { label: string; emoji: string }> = {
  francaise: { label: 'Française', emoji: '🥖' },
  mediterraneenne: { label: 'Méditerranée', emoji: '🫒' },
  italienne: { label: 'Italie', emoji: '🍅' },
  espagnole: { label: 'Espagne', emoji: '🥘' },
  orientale: { label: 'Maghreb et Orient', emoji: '🧆' },
  indienne: { label: 'Inde', emoji: '🍛' },
  asiatique: { label: 'Asie', emoji: '🥢' },
  mexicaine: { label: 'Tex-mex', emoji: '🌮' },
  africaine: { label: 'Afrique', emoji: '🥜' },
  antillaise: { label: 'Antilles et Amérique latine', emoji: '🌴' },
  americaine: { label: 'Amérique', emoji: '🍔' },
  'europe-centrale': { label: 'Europe centrale', emoji: '🥔' },
}

/** Profil retenu quand rien ne ressort : la cuisine familiale. */
export const DEFAULT_FLAVOR: Flavor = 'francaise'

const TITLE_RULES: [Flavor, RegExp, number][] = [
  ['asiatique', /teriyaki|\bwok\b|cantonais|\bthai|pad thai|ramen|udon|soba|bo bun|\bnems?\b|gyoza|katsu|yakitori|satay|riz frit|nouilles sautees|au caramel|laque|bibimbap|\bpho\b|coreen|japonais|vietnam|chinois|sichuan|tom yum|kimchi/, 4],
  ['indienne', /curry|\bdahl?\b|tikka|masala|korma|biryani|tandoori|chana|aloo|palak|indien|samoussa/, 3],
  ['orientale', /tajine|couscous|falafel|chakchouka|shakshuka|houmous|mezze|kefta|taboule|harira|pastilla|merguez|libanais|marocain|oriental|chorba/, 4],
  ['mexicaine', /chili|\btex|\bmex|fajita|burrito|quesadilla|enchilada|\btacos?\b|nachos|guacamole|tortillas? (?!de patatas)/, 4],
  ['italienne', /lasagne|bolognaise|carbonara|pesto|norma|gnocchi|polenta|pizza|ossobuco|piccata|parmigiana|minestrone|italien|spaghetti|tagliatelle|\bpenne|orzo|calzone|cannelloni|arrabbiata|puttanesca|saltimbocca|risotto|ravioli|tortellini|bruschetta|focaccia|arancini|linguine|rigatoni|fusilli|farfalle|amatriciana|alfredo|cacio|toscan|frittata|panzanella|pasta e/, 4],
  ['mediterraneenne', /provencale|ratatouille|moussaka|\bgrec|souvlaki|\btian\b|pistou|nicoise|tapenade|mediterran|halloumi|caponata|du soleil|feta/, 3],
  ['espagnole', /paella|chorizo|tortilla de patatas|espagnol|basquaise|piperade|gaspacho|patatas|fideua|tapas|romesco/, 4],
  ['africaine', /\bmafe|yassa|thieb|tieb|poulet dg|africain|senegal|maffe/, 5],
  ['antillaise', /colombo|antillais|creole|accras|rougail|\bcari\b|moqueca|bresilien|feijoada|jamaicain|jerk/, 5],
  ['americaine', /burger|\bbbq\b|barbecue|coleslaw|mac and cheese|pulled|cajun|hot dog|cesar|caesar|cobb/, 5],
  ['europe-centrale', /goulash|paprikash|stroganoff|strogonoff|bortsch|bigos|kasha|rosti|pierogi|schnitzel|spaetzle/, 7],
  ['francaise', /bourguignon|blanquette|pot-au-feu|pot au feu|cassoulet|tartiflette|parmentier|dauphinois|carbonade|navarin|potee|quiche|croque|hachis|choucroute|raclette|daube|fricassee|normande|lyonnaise|savoyard|vol-au-vent|flamiche|galette|crepe|gratin|veloute|pot-au|en papillote|a la moutarde|aux lentilles/, 3],
  ['francaise', /tarte flambee|flammekueche|alsacien|bouillabaisse|garbure|chaudree|piperade/, 6],
]

const FAMILY_RULES: Record<string, [Flavor, number][]> = {
  curry: [['indienne', 2]],
  dahl: [['indienne', 4]],
  tajine: [['orientale', 4]],
  couscous: [['orientale', 4]],
  chili: [['mexicaine', 4]],
  lasagnes: [['italienne', 3]],
  pates: [['italienne', 1.5]],
  pizza: [['italienne', 4]],
  wok: [['asiatique', 4]],
  'riz-saute': [['asiatique', 3]],
  saute: [['asiatique', 1]],
  gratin: [['francaise', 2]],
  mijote: [['francaise', 1.5]],
  quiche: [['francaise', 3]],
  'roti-four': [['francaise', 1]],
  soupe: [['francaise', 1]],
  omelette: [['francaise', 1]],
  galettes: [['francaise', 0.5]],
  wrap: [['mexicaine', 2]],
  burger: [['americaine', 4]],
  farci: [['mediterraneenne', 1]],
  brochettes: [['mediterraneenne', 1]],
}

const INGREDIENT_RULES: Record<string, [Flavor, number][]> = {
  'sauce-soja': [['asiatique', 2]], 'sauce-poisson': [['asiatique', 3]], 'huile-sesame': [['asiatique', 2]],
  'cinq-epices': [['asiatique', 3]], nouilles: [['asiatique', 2]], 'nouilles-riz': [['asiatique', 3]], udon: [['asiatique', 3]],
  soba: [['asiatique', 3]], 'poelee-asiatique': [['asiatique', 3]], 'pak-choi': [['asiatique', 3]], 'chou-chinois': [['asiatique', 2]],
  'germes-soja': [['asiatique', 3]], 'sauce-hoisin': [['asiatique', 4]], miso: [['asiatique', 3]], 'vinaigre-riz': [['asiatique', 3]],
  'pate-curry-rouge': [['asiatique', 5]], 'pate-curry-vert': [['asiatique', 5]], citronnelle: [['asiatique', 4]], gingembre: [['asiatique', 1]],
  'citron-vert': [['asiatique', 1]], 'lait-coco': [['asiatique', 1], ['indienne', 1]], edamame: [['asiatique', 2]],
  'graines-sesame': [['asiatique', 1]], badiane: [['asiatique', 3]], tofu: [['asiatique', 1]], 'tofu-fume': [['asiatique', 1]],
  curry: [['indienne', 2]], 'garam-masala': [['indienne', 4]], curcuma: [['indienne', 1.5]], cardamome: [['indienne', 2]],
  'lentilles-corail': [['indienne', 1]], 'coriandre-moulue': [['indienne', 1]],
  'ras-el-hanout': [['orientale', 4]], cumin: [['orientale', 1], ['mexicaine', 0.5]], semoule: [['orientale', 2]], boulgour: [['orientale', 1]],
  'pois-chiches': [['orientale', 1]], 'abricots-secs': [['orientale', 2]], 'raisins-secs': [['orientale', 1]], pruneaux: [['orientale', 2]],
  cannelle: [['orientale', 1]], zaatar: [['orientale', 3]], sumac: [['orientale', 3]], tahini: [['orientale', 3]], harissa: [['orientale', 3]],
  merguez: [['orientale', 2]], menthe: [['orientale', 1]], 'farine-pois-chiche': [['orientale', 1], ['indienne', 1]],
  'haricots-rouges': [['mexicaine', 2]], 'haricots-noirs': [['mexicaine', 3]], mais: [['mexicaine', 1.5]], tortilla: [['mexicaine', 3]],
  piment: [['mexicaine', 1]], avocat: [['mexicaine', 1.5]],
  pesto: [['italienne', 3]], parmesan: [['italienne', 2]], mozzarella: [['italienne', 2]], basilic: [['italienne', 1.5]], origan: [['italienne', 1]],
  'coulis-tomate': [['italienne', 1]], spaghetti: [['italienne', 1.5]], tagliatelles: [['italienne', 1.5]], lasagnes: [['italienne', 3]],
  gnocchi: [['italienne', 2]], polenta: [['italienne', 2]], orzo: [['italienne', 2]], 'pate-pizza': [['italienne', 3]], 'tomates-sechees': [['italienne', 2]],
  'herbes-provence': [['mediterraneenne', 2]], 'olives-noires': [['mediterraneenne', 2]], 'olives-vertes': [['mediterraneenne', 1], ['orientale', 0.5]],
  feta: [['mediterraneenne', 2.5]], halloumi: [['mediterraneenne', 2]], aubergine: [['mediterraneenne', 1]], courgette: [['mediterraneenne', 0.5]],
  tomate: [['mediterraneenne', 0.5]], romarin: [['mediterraneenne', 0.5]],
  chorizo: [['espagnole', 3]], 'paprika-fume': [['espagnole', 2]], paprika: [['espagnole', 0.5], ['europe-centrale', 0.5]], 'riz-rond': [['espagnole', 2]],
  'piment-espelette': [['espagnole', 1], ['francaise', 1]],
  'beurre-cacahuete': [['africaine', 3]], 'patate-douce': [['africaine', 0.5]],
  colombo: [['antillaise', 4]],
  moutarde: [['francaise', 1.5]], 'moutarde-ancienne': [['francaise', 2]], 'vin-blanc': [['francaise', 1.5]], 'vin-rouge': [['francaise', 2]],
  cidre: [['francaise', 2]], biere: [['francaise', 1]], 'creme-riz': [['francaise', 1]], lardons: [['francaise', 1.5]], reblochon: [['francaise', 4]],
  raclette: [['francaise', 4]], comte: [['francaise', 2]], emmental: [['francaise', 1]], chevre: [['francaise', 1]], bleu: [['francaise', 1.5]],
  thym: [['francaise', 0.5]], laurier: [['francaise', 1]], bouillon: [['francaise', 0.5]], echalote: [['francaise', 1]], champignon: [['francaise', 0.5]],
  'pomme-de-terre': [['francaise', 0.5]], poireau: [['francaise', 1]], navet: [['francaise', 1]], 'chou-vert': [['francaise', 1]],
  'saucisse-morteau': [['francaise', 3]], 'saucisse-toulouse': [['francaise', 2]], 'canard-confit': [['francaise', 3]], 'jambon-blanc': [['francaise', 1]],
  'pate-brisee': [['francaise', 2]], 'pate-feuilletee': [['francaise', 1.5]], 'galette-sarrasin': [['francaise', 3]], muscade: [['francaise', 0.5]],
}

export function flavorScores(recipe: Pick<Recipe, 'title' | 'family' | 'ingredients'>, ingredients?: Map<string, Ingredient>): Map<Flavor, number> {
  const scores = new Map<Flavor, number>()
  const add = (f: Flavor, w: number) => scores.set(f, (scores.get(f) ?? 0) + w)
  const title = normalizeText(recipe.title)
  for (const [f, re, w] of TITLE_RULES) if (re.test(title)) add(f, w)
  for (const [f, w] of FAMILY_RULES[recipe.family ?? ''] ?? []) add(f, w)
  for (const ri of recipe.ingredients) {
    let key = ri.ingredient_id && INGREDIENT_RULES[ri.ingredient_id] ? ri.ingredient_id : null
    if (!key) {
      // Ingrédient ajouté à la main ou texte libre : on cherche un mot-clé du tableau dans le nom
      // (« Sauce soja salée » → sauce-soja), mot entier pour éviter « maison » → maïs.
      const name = (ri.ingredient_id ? ingredients?.get(ri.ingredient_id)?.name : null) ?? ri.name ?? ''
      const n = `-${normalizeText(name).replace(/[^a-z0-9]+/g, '-')}-`
      if (n.length > 2) key = RULE_KEYS.find((k) => n.includes(`-${k}-`)) ?? null
    }
    for (const [f, w] of (key && INGREDIENT_RULES[key]) || []) add(f, w)
  }
  return scores
}

const RULE_KEYS = Object.keys(INGREDIENT_RULES).sort((a, b) => b.length - a.length)

/** Profil de saveurs d'une recette. */
export function inferFlavor(recipe: Pick<Recipe, 'title' | 'family' | 'ingredients'>, ingredients?: Map<string, Ingredient>): Flavor {
  let best: Flavor = DEFAULT_FLAVOR
  let bestScore = 2.5 // en dessous, rien ne ressort : cuisine familiale
  for (const [f, s] of flavorScores(recipe, ingredients)) if (s > bestScore) { best = f; bestScore = s }
  return best
}
