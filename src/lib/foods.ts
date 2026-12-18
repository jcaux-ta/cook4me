import type { Ingredient } from './types'

// ---------------------------------------------------------------------------
// Groupes d'aliments
// ---------------------------------------------------------------------------
// Les ingrédients du catalogue portent une colonne `food_group` (données de départ).
// Pour les ingrédients ajoutés à la main sans groupe, et les lignes en texte libre,
// on devine le groupe d'après le nom et le rayon.

export type FoodGroup =
  | 'viande-rouge' | 'volaille' | 'porc' | 'charcuterie'
  | 'poisson-maigre' | 'poisson-gras' | 'fruits-de-mer'
  | 'oeuf' | 'legumineuse' | 'soja'
  | 'legume' | 'fruit' | 'feculent' | 'cereale-complete'
  | 'fromage' | 'laitier' | 'matiere-grasse' | 'oleagineux'
  | 'condiment' | 'epice' | 'herbe' | 'sucre' | 'boisson'

export const FOOD_GROUPS: FoodGroup[] = [
  'viande-rouge', 'volaille', 'porc', 'charcuterie', 'poisson-maigre', 'poisson-gras', 'fruits-de-mer',
  'oeuf', 'legumineuse', 'soja', 'legume', 'fruit', 'feculent', 'cereale-complete', 'fromage', 'laitier',
  'matiere-grasse', 'oleagineux', 'condiment', 'epice', 'herbe', 'sucre', 'boisson',
]

/** Sources de protéines (le « plat principal » d'une recette). */
export const PROTEIN_GROUPS = new Set<FoodGroup>(['viande-rouge', 'volaille', 'porc', 'charcuterie', 'poisson-maigre', 'poisson-gras', 'fruits-de-mer', 'oeuf', 'legumineuse', 'soja'])
export const STARCH_GROUPS = new Set<FoodGroup>(['feculent', 'cereale-complete'])

export function normalizeText(s: string): string {
  return s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().replace(/œ/g, 'oe').replace(/æ/g, 'ae')
}

// Règles du plus spécifique au plus général (le premier qui correspond gagne).
const RULES: [FoodGroup, RegExp][] = [
  ['charcuterie', /lardon|chorizo|jambon|bacon|saucisse|saucisson|pancetta|coppa|rillette|pate de campagne|merguez|knack|salami|speck/],
  ['poisson-gras', /saumon|sardine|maquereau|truite|hareng|anchois/],
  ['fruits-de-mer', /crevette|moule|calamar|encornet|seiche|poulpe|saint-jacques|coquille|crabe|homard|langoustine|gambas|surimi/],
  ['poisson-maigre', /colin|cabillaud|thon|merlu|lieu|limande|sole|dorade|bar\b|loup|poisson|merlan|eglefin|haddock|tilapia|julienne|lotte/],
  ['volaille', /poulet|dinde|canard|pintade|volaille|caille/],
  ['porc', /porc|echine|filet mignon|cotelette|travers|roti de porc/],
  ['viande-rouge', /boeuf|veau|agneau|mouton|steak|bavette|paleron|macreuse|gigot|hache|entrecote|cheval|gibier|chevreuil/],
  ['soja', /tofu|tempeh|(?<!sauce )soja|edamame/],
  ['legumineuse', /lentille|pois chiche|haricots? (rouge|blanc|noir|coco|tarbais|azuki|mungo)|feve|flageolet|pois casse|dahl/],
  ['oeuf', /\boeufs?\b/],
  ['fromage', /fromage|emmental|parmesan|comte|mozzarella|feta|chevre|reblochon|raclette|gruyere|cheddar|roquefort|bleu|brie|camembert|halloumi|ricotta|mascarpone|burrata|tomme|beaufort|pecorino|cantal/],
  ['laitier', /lait(?! de coco)|creme(?! de riz)|yaourt|skyr|faisselle/],
  ['matiere-grasse', /huile|beurre(?! de cacahu)|margarine|graisse|saindoux|creme de riz|lait de coco|creme de coco/],
  ['oleagineux', /cacahu|amande|noisette|noix|pistache|cajou|sesame(?! huile)|pignon|graines|beurre de cacahu/],
  ['cereale-complete', /complet|boulgour|sarrasin|epeautre|avoine|orge|riz brun|riz complet|millet/],
  ['feculent', /pate|spaghetti|tagliatelle|coquillette|lasagne|penne|fusilli|nouille|vermicelle|gnocchi|riz|semoule|couscous|polenta|pomme de terre|pommes de terre|patate|farine|pain|chapelure|tortilla|wrap|galette de ble|mais|maizena|fecule|ble\b|biscotte|crouton/],
  ['fruit', /pomme(?! de terre)|poire|banane|orange|citron|clementine|mandarine|pamplemousse|fraise|framboise|myrtille|fruits rouges|cerise|abricot|peche|nectarine|prune|raisin|ananas|mangue|kiwi|figue|datte|melon|pasteque|grenade|coing|rhubarbe/],
  ['herbe', /persil|coriandre|basilic|ciboulette|menthe|aneth|estragon|cerfeuil|romarin frais|sauge|thym frais/],
  ['epice', /sel\b|poivre|cumin|curry|curcuma|garam|ras el|colombo|paprika|cannelle|muscade|cinq-epices|piment|gingembre moulu|herbes de provence|thym|origan|laurier|cardamome|clou de girofle|safran|vanille|anis|fenugrec|za'?atar|sumac|romarin/],
  ['sucre', /sucre|miel|sirop|chocolat|cacao|confiture|cassonade|caramel|levure/],
  ['boisson', /vin\b|vin |biere|cidre|alcool|rhum|cognac|porto|jus/],
  ['condiment', /sauce|vinaigre|moutarde|bouillon|concentre|ketchup|mayonnaise|pesto|olive|capre|cornichon|harissa|tahin|miso|nuoc/],
  ['legume', /oignon|echalote|ail\b|gingembre|carotte|courgette|aubergine|tomate|champignon|brocoli|chou|poireau|courge|butternut|potimarron|navet|panais|celeri|fenouil|epinard|salade|laitue|haricots? verts?|petits? pois|asperge|artichaut|betterave|concombre|radis|blette|legume|wok|poelee|mache|roquette|cresson|patisson|topinambour|edamame/],
]

/** Devine le groupe d'un aliment d'après son nom (et son rayon en dernier recours). */
export function guessFoodGroup(name: string, aisle?: string | null): FoodGroup | null {
  const n = normalizeText(name)
  for (const [g, re] of RULES) if (re.test(n)) return g
  if (aisle === 'Fruits et légumes') return 'legume'
  if (aisle === 'Boucherie et volaille') return 'viande-rouge'
  if (aisle === 'Poissonnerie') return 'poisson-maigre'
  if (aisle === 'Épices et condiments') return 'condiment'
  return null
}

/** Groupe d'un ingrédient : celui du catalogue s'il est renseigné, sinon deviné. */
export function foodGroupOf(ing: Pick<Ingredient, 'id' | 'name' | 'aisle'> & { food_group?: string | null }): FoodGroup | null {
  if (ing.food_group && (FOOD_GROUPS as string[]).includes(ing.food_group)) return ing.food_group as FoodGroup
  return guessFoodGroup(`${ing.name} ${ing.id.replace(/-/g, ' ')}`, ing.aisle)
}
