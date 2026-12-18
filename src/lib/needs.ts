import type { Nutrition } from './nutrition'

// ---------------------------------------------------------------------------
// Besoins en énergie du foyer et portions ajustées
// ---------------------------------------------------------------------------
// Chaque personne a ses besoins de la journée (kcal). Le menu couvre le déjeuner et le dîner,
// qui représentent `share` de la journée (65 % par défaut : le petit-déjeuner, le goûter et
// le gâteau font le reste). Chaque repas du menu vise donc kcal × share / 2.
//
// Une recette donne N portions « standard » (celles de la fiche). Pour coller aux besoins,
// les quantités sont multipliées par un facteur : besoin moyen d'un repas / kcal d'une portion.
// Chaque personne prend ensuite sa part : son besoin / besoin moyen (1,1 part, 0,9 part…).

export interface Person {
  name: string
  /** besoins de la journée, en kcal */
  kcal: number
  /** données facultatives, gardées pour refaire l'estimation */
  sex?: 'f' | 'h'
  age?: number
  /** cm */
  height?: number
  /** kg */
  weight?: number
  /** niveau d'activité physique (NAP) */
  activity?: number
}

export const DEFAULT_MENU_SHARE = 0.65
export const MENU_SHARE_OPTIONS = [0.55, 0.6, 0.65, 0.7, 0.75, 0.8]

/** Bornes du facteur de portion : au-delà, on propose plutôt un accompagnement ou une autre recette. */
export const FACTOR_MIN = 0.6
export const FACTOR_MAX = 2

export const KCAL_MIN = 1200
export const KCAL_MAX = 4500

export const ACTIVITY_LEVELS: { value: number; label: string; hint: string }[] = [
  { value: 1.4, label: 'Sédentaire', hint: 'travail assis, peu de marche' },
  { value: 1.6, label: 'Actif', hint: 'souvent debout, ou 30 min de marche par jour' },
  { value: 1.8, label: 'Très actif', hint: 'métier physique, ou sport 3 à 4 fois par semaine' },
  { value: 2.0, label: 'Sportif', hint: 'entraînement soutenu presque tous les jours' },
]

/**
 * Besoins de la journée estimés : métabolisme de base de Mifflin-St Jeor × niveau d'activité
 * (valeurs NAP de l'EFSA). Arrondi à 10 kcal. null si une donnée manque.
 */
export function estimateKcal(p: Pick<Person, 'sex' | 'age' | 'height' | 'weight' | 'activity'>): number | null {
  const { sex, age, height, weight, activity } = p
  if (!sex || !age || !height || !weight || !activity) return null
  if (age < 15 || age > 100 || height < 120 || height > 230 || weight < 30 || weight > 250) return null
  const bmr = 10 * weight + 6.25 * height - 5 * age + (sex === 'h' ? 5 : -161)
  return Math.round((bmr * activity) / 10) * 10
}

export interface Needs {
  people: Person[]
  /** part de la journée couverte par le déjeuner + le dîner */
  share: number
  /** kcal visées par repas, pour chaque personne */
  perMeal: number[]
  /** repas moyen (kcal), ou null si les besoins ne sont pas renseignés */
  average: number | null
  /** les quantités des recettes suivent les besoins */
  adjust: boolean
}

export function validPeople(people: Person[] | null | undefined): Person[] {
  return (people ?? []).filter((p) => p && Number.isFinite(p.kcal) && p.kcal >= KCAL_MIN / 2 && p.kcal <= KCAL_MAX)
}

export function householdNeeds(people: Person[] | null | undefined, share = DEFAULT_MENU_SHARE, adjust = true): Needs {
  const list = validPeople(people)
  const s = Number.isFinite(share) && share > 0.3 && share <= 1 ? share : DEFAULT_MENU_SHARE
  const perMeal = list.map((p) => (p.kcal * s) / 2)
  const average = perMeal.length ? perMeal.reduce((a, b) => a + b, 0) / perMeal.length : null
  return { people: list, share: s, perMeal, average, adjust: adjust && average !== null }
}

/** Nombre de personnes qui mangent les repas du menu (2 tant que rien n'est réglé). */
export function householdSize(people: Person[] | null | undefined): number {
  const n = validPeople(people).length
  return n > 0 ? n : 2
}

export interface PortionFit {
  /** multiplicateur des quantités de la fiche */
  factor: number
  /** le facteur a atteint une borne : le repas reste un peu loin de l'objectif */
  clamped: boolean
  /** écart relatif restant au repas visé (négatif : repas trop léger) */
  gap: number
  /** apports d'une part moyenne, sur les quantités arrondies du jour type (ce qu'affichent la fiche et le bilan) */
  plate?: Nutrition
}

/** Facteur de portion pour qu'un repas moyen apporte `target` kcal. */
export function portionFit(kcalPerPortion: number, target: number | null): PortionFit {
  if (!target || !(kcalPerPortion > 0)) return { factor: 1, clamped: false, gap: 0 }
  const raw = target / kcalPerPortion
  const factor = Math.min(FACTOR_MAX, Math.max(FACTOR_MIN, raw))
  return { factor, clamped: factor !== raw, gap: (kcalPerPortion * factor - target) / target }
}

/** Part du plat de chaque personne, en « portions moyennes » (1,12 ; 0,88…). */
export function personShares(needs: Needs): number[] {
  if (!needs.average) return needs.people.map(() => 1)
  return needs.perMeal.map((m) => m / needs.average!)
}
