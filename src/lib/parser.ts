import type { Ingredient, QtyUnit, RecipeIngredient } from './types'
import { scaleQuantity } from './quantities'

/** Résultat de l'analyse d'un texte de recette collé. */
export interface ParsedRecipe {
  title: string
  servingsFound: number | null
  prep_min: number | null
  cook_min: number | null
  rest_min: number | null
  ingredients: RecipeIngredient[]
  steps: string[]
  /** Lignes d'ingrédients non reconnues dans le catalogue */
  unmatched: string[]
}

export function normalize(s: string): string {
  return s.toLowerCase().replace(/œ/g, 'oe').replace(/æ/g, 'ae')
    .normalize('NFD').replace(/[̀-ͯ]/g, '')
    .replace(/[^a-z0-9 ]+/g, ' ').replace(/\s+/g, ' ').trim()
}

const singular = (w: string) => (w.length > 3 ? w.replace(/(eaux|aux)$/, (m) => (m === 'eaux' ? 'eau' : 'al')).replace(/[sx]$/, '') : w)
const STOP = new Set(['de', 'du', 'des', 'la', 'le', 'les', 'l', 'd', 'a', 'au', 'aux', 'en', 'et', 'ou', 'un', 'une', 'pour', 'frais', 'fraiche', 'fraiches', 'surgele', 'surgeles', 'nature', 'environ', 'gros', 'grosse', 'petit', 'petite', 'moyen', 'moyenne', 'bien', 'mur', 'murs'])
const words = (s: string) => normalize(s).split(' ').filter((w) => w && !STOP.has(w)).map(singular)

const UNIT_PATTERNS: [RegExp, QtyUnit, number][] = [
  [/^(kg|kilos?|kilogrammes?)\b/, 'g', 1000],
  [/^(g|gr|grammes?)\b/, 'g', 1],
  [/^(l|litres?)\b/, 'ml', 1000],
  [/^(dl|decilitres?)\b/, 'ml', 100],
  [/^(cl|centilitres?)\b/, 'ml', 10],
  [/^(ml|millilitres?)\b/, 'ml', 1],
  [/^(c\.? ?a\.? ?s\.?|cas|cs|cuil(l?ere)?s?\.? a soupe|c\.? a soupe|cuilleres? a soupe|cuillere a soupe|tbsp)\b/, 'cs', 1],
  [/^(c\.? ?a\.? ?c\.?|cac|cc|cuil(l?ere)?s?\.? a cafe|c\.? a cafe|cuilleres? a cafe|tsp)\b/, 'cc', 1],
  [/^(pincees?)\b/, 'pincee', 1],
]
/** Mots qui désignent un contenant ou une pièce : la quantité reste un nombre de pièces. */
const PIECE_WORDS = /^(gousses?|boites?|bottes?|tranches?|branches?|feuilles?|cubes?|sachets?|briques?|rouleaux?|pots?|bocaux?|bocal|filets?|paves?|brins?|tetes?|pieces?|morceaux?)\b/

const FRACTION_CHARS: Record<string, number> = { '½': 0.5, '¼': 0.25, '¾': 0.75, '⅓': 1 / 3, '⅔': 2 / 3 }

function parseNumber(s: string): number | null {
  s = s.trim()
  const ch = FRACTION_CHARS[s.slice(-1)]
  if (ch !== undefined) {
    const whole = s.slice(0, -1).trim()
    return (whole ? Number(whole.replace(',', '.')) : 0) + ch
  }
  const frac = s.match(/^(\d+)\s*\/\s*(\d+)$/)
  if (frac) return Number(frac[1]) / Number(frac[2])
  const n = Number(s.replace(',', '.'))
  return Number.isFinite(n) ? n : null
}

export interface ParsedLine { quantity: number | null; unit: QtyUnit | null; name: string; pieceWord: string | null }

export function parseIngredientLine(raw: string): ParsedLine {
  let line = raw.replace(/^[\s\-•*·–—✓▢□☐]+/, '').trim()
  let quantity: number | null = null
  const numMatch = line.match(/^(\d+\s*[½¼¾⅓⅔]|\d+[.,]\d+|\d+\s*\/\s*\d+|\d+|[½¼¾⅓⅔])\s*/)
  if (numMatch) {
    quantity = parseNumber(numMatch[1])
    line = line.slice(numMatch[0].length)
  } else if (/^(une?|un)\s/i.test(line)) {
    quantity = 1
    line = line.replace(/^(une?|un)\s+/i, '')
  } else if (/^(quelques|un peu|sel|poivre)/i.test(line)) {
    quantity = null
  }
  let unit: QtyUnit | null = null
  const norm = normalize(line)
  let pieceWord: string | null = null
  for (const [re, u, mult] of UNIT_PATTERNS) {
    const m = norm.match(re)
    if (m) {
      unit = u
      if (quantity !== null) quantity *= mult
      line = stripWords(line, m[0])
      break
    }
  }
  if (!unit) {
    const m = norm.match(PIECE_WORDS)
    if (m) { pieceWord = m[0]; line = stripWords(line, m[0]) }
  }
  line = line.replace(/^(de |d['’]|du |des )/i, '').trim()
  if (quantity === null && /\b(selon|au gout|q\.?s\.?)\b/i.test(raw)) unit = 'qs'
  return { quantity, unit, name: line, pieceWord }
}

/** Retire du début de `line` autant de mots que `normalizedPrefix` en contient. */
function stripWords(line: string, normalizedPrefix: string): string {
  const n = normalizedPrefix.trim().split(' ').length
  const parts = line.trim().split(/\s+/)
  let rest = parts.slice(n).join(' ')
  // « c. à s. » s'écrit parfois sans espace : on nettoie les restes de ponctuation
  rest = rest.replace(/^[.\s]+/, '')
  return rest
}

/**
 * Équivalences : un ingrédient courant est remplacé par sa version sans lactose
 * (beurre, lait, crème), et quelques noms ambigus sont fixés.
 */
const ALIASES: Record<string, string> = {
  'beurre': 'beurre-sans-lactose', 'beurre doux': 'beurre-sans-lactose', 'beurre demi sel': 'beurre-sans-lactose', 'beurre mou': 'beurre-sans-lactose', 'beurre fondu': 'beurre-sans-lactose',
  'lait': 'lait-sans-lactose', 'lait entier': 'lait-sans-lactose', 'lait demi ecreme': 'lait-sans-lactose',
  'creme': 'creme-riz', 'creme fraiche': 'creme-riz', 'creme liquide': 'creme-riz', 'creme epaisse': 'creme-riz', 'creme entiere': 'creme-riz',
  'sucre': 'sucre', 'sucre semoule': 'sucre', 'sucre poudre': 'sucre', 'farine': 'farine', 'chocolat': 'chocolat-noir',
}

/** Trouve l'ingrédient du catalogue le plus proche du nom donné. */
export function matchIngredient(name: string, catalogue: Ingredient[]): Ingredient | null {
  const target = words(name.replace(/\(.*?\)/g, '').split(/,| pour | coupe| hache| emince/)[0])
  if (!target.length) return null
  const alias = ALIASES[target.join(' ')]
  if (alias) {
    const hit = catalogue.find((i) => i.id === alias)
    if (hit) return hit
  }
  let best: Ingredient | null = null
  let bestScore = 0
  for (const ing of catalogue) {
    const candidates = [ing.name, ing.plural_name ?? '', ing.id.replace(/-/g, ' ')].filter(Boolean)
    for (const c of candidates) {
      const cw = words(c.replace(/\(.*?\)/g, ''))
      if (!cw.length) continue
      const common = target.filter((w) => cw.includes(w)).length
      // En français, le premier mot porte le sens (« graines de courge » n'est pas de la courge).
      if (!common || !cw.includes(target[0])) continue
      // On privilégie les noms dont tous les mots sont présents, puis les plus courts.
      const score = common / cw.length + common / target.length + (cw[0] === target[0] ? 0.5 : 0)
      if (score > bestScore) { bestScore = score; best = ing }
    }
  }
  return bestScore >= 1 ? best : null
}

const HEADER_INGR = /^(ingr[ée]dients?)\b/i
const HEADER_STEPS = /^(pr[ée]paration|[ée]tapes?|instructions?|recette|d[ée]roul[ée]|m[ée]thode)\b\s*:?\s*$/i

function parseDuration(text: string, label: RegExp): number | null {
  const m = text.match(new RegExp(label.source + String.raw`\s*:?\s*(\d+)\s*(h|heures?|min|minutes?|mn)\s*(\d+)?\s*(min|minutes?|mn)?`, 'i'))
  if (!m) return null
  const a = Number(m[2])
  if (/^h/i.test(m[3])) return a * 60 + (m[4] ? Number(m[4]) : 0)
  return a
}

/** Analyse un texte de recette trouvé ailleurs et le ramène à `targetServings` portions. */
/** `targetServings` null : on garde les quantités telles quelles (gâteaux). */
export function parseRecipeText(text: string, catalogue: Ingredient[], targetServings: number | null = 4): ParsedRecipe {
  const lines = text.split(/\r?\n/).map((l) => l.trim()).filter(Boolean)
  const servMatch = text.match(/pour\s+(\d+)\s*(personnes?|pers\.?|portions?|parts?|convives?|gourmands?)/i)
    ?? text.match(/(\d+)\s*(personnes?|portions?|parts?)\b/i)
    ?? text.match(/(?:portions?|parts?|personnes?)\s*:?\s*(\d+)/i)
  const servingsFound = servMatch ? Number(servMatch[1]) : null

  const prep_min = parseDuration(text, /(pr[ée]paration|temps de pr[ée]paration)/)
  const cook_min = parseDuration(text, /(cuisson|temps de cuisson)/)
  const rest_min = parseDuration(text, /(repos|temps de repos)/)

  let title = ''
  const ingLines: string[] = []
  const stepLines: string[] = []
  let section: 'none' | 'ing' | 'steps' = 'none'
  for (const line of lines) {
    if (HEADER_INGR.test(line)) { section = 'ing'; continue }
    if (HEADER_STEPS.test(line)) { section = 'steps'; continue }
    if (/^(temps|pr[ée]paration|cuisson|repos|difficult[ée]|co[uû]t|portions?|pour \d+)\b.*\d/i.test(line) && line.length < 60) continue
    if (section === 'none') {
      if (!title) { title = line.replace(/^#+\s*/, ''); continue }
      if (/^[\-•*·]?\s*(\d|½|¼|¾|une?\s)/.test(line) && line.length < 80) ingLines.push(line)
      continue
    }
    if (section === 'ing') {
      // Une ligne longue et sans quantité marque souvent le début des étapes.
      if (line.length > 90 && !/^\s*[\-•*]?\s*\d/.test(line)) { section = 'steps'; stepLines.push(line); continue }
      ingLines.push(line)
    } else stepLines.push(line)
  }

  const ratio = servingsFound && targetServings ? targetServings / servingsFound : 1
  const ingredients: RecipeIngredient[] = []
  const unmatched: string[] = []
  ingLines.forEach((line, position) => {
    const p = parseIngredientLine(line)
    const ing = matchIngredient(p.name, catalogue)
    let unit: QtyUnit | null = p.unit
    let quantity = p.quantity
    if (ing) {
      if (unit === null) unit = ing.unit === 'piece' ? null : quantity === null ? 'qs' : 'piece'
      // Unité de base de l'ingrédient : on la laisse implicite (null)
      if (unit === ing.unit) unit = null
      // Ingrédient compté à la pièce mais donné en grammes : on garde le nom libre
      if (ing.unit === 'piece' && (unit === 'g' || unit === 'ml')) {
        unmatched.push(line)
        ingredients.push({ position, ingredient_id: null, name: p.name, quantity: scale(quantity, unit, ratio, false), unit, note: null })
        return
      }
      if (ing.unit !== 'piece' && unit === 'piece') { unit = 'qs'; quantity = null }
      const eff = (unit ?? ing.unit) as QtyUnit
      ingredients.push({ position, ingredient_id: ing.id, name: null, quantity: scale(quantity, eff, ratio, ing.is_seasoning), unit, note: null })
    } else {
      unmatched.push(line)
      const eff: QtyUnit = unit ?? (quantity === null ? 'qs' : 'piece')
      ingredients.push({ position, ingredient_id: null, name: p.pieceWord ? `${p.name} (${p.pieceWord})` : p.name, quantity: scale(quantity, eff, ratio, false), unit: eff, note: null })
    }
  })

  const steps = stepLines.map((l) => l.replace(/^(\d+[.)-]|étape \d+\s*:?|[\-•*])\s*/i, '').trim()).filter(Boolean)
  return { title: title || 'Nouvelle recette', servingsFound, prep_min, cook_min, rest_min, ingredients, steps, unmatched }
}

function scale(q: number | null, unit: QtyUnit, ratio: number, seasoning: boolean): number | null {
  return scaleQuantity(q, unit, ratio, seasoning)
}
