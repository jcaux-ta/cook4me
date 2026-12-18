import type { Category } from './types'

export const CATEGORY_LABEL: Record<Category, string> = { viande: 'Viande', poisson: 'Poisson', vegetarien: 'Végétarien' }
export const CATEGORY_ICON: Record<Category, string> = { viande: '🍗', poisson: '🐟', vegetarien: '🥕' }

export const FAMILIES: Record<string, { label: string; emoji: string }> = {
  curry: { label: 'Curry', emoji: '🍛' },
  dahl: { label: 'Dahl', emoji: '🍲' },
  chili: { label: 'Chili', emoji: '🌶️' },
  gratin: { label: 'Gratin', emoji: '🧀' },
  lasagnes: { label: 'Lasagnes', emoji: '🫕' },
  pates: { label: 'Pâtes', emoji: '🍝' },
  'riz-saute': { label: 'Riz sauté', emoji: '🍳' },
  'riz-plat': { label: 'Plat de riz', emoji: '🥘' },
  mijote: { label: 'Mijoté', emoji: '🥘' },
  tajine: { label: 'Tajine', emoji: '🫖' },
  couscous: { label: 'Couscous', emoji: '🥙' },
  saute: { label: 'Sauté', emoji: '🥢' },
  wok: { label: 'Wok', emoji: '🥡' },
  poelee: { label: 'Poêlée', emoji: '🍳' },
  'roti-four': { label: 'Au four', emoji: '🔥' },
  quiche: { label: 'Quiche et tarte', emoji: '🥧' },
  boulettes: { label: 'Boulettes', emoji: '🧆' },
  galettes: { label: 'Galettes', emoji: '🥞' },
  omelette: { label: 'Omelette', emoji: '🍳' },
  soupe: { label: 'Soupe', emoji: '🥣' },
  bol: { label: 'Bol complet', emoji: '🥗' },
  salade: { label: 'Salade complète', emoji: '🥗' },
  pizza: { label: 'Pizza et tarte flambée', emoji: '🍕' },
  wrap: { label: 'Wraps, tacos et pitas', emoji: '🌯' },
  burger: { label: 'Burger', emoji: '🍔' },
  farci: { label: 'Légumes farcis', emoji: '🍅' },
  brochettes: { label: 'Brochettes', emoji: '🍢' },
  grillade: { label: 'Grillade', emoji: '🥩' },
  papillote: { label: 'Papillote', emoji: '🐟' },
  gateau: { label: 'Gâteau', emoji: '🍰' },
}

export function familyLabel(f: string | null): string {
  if (!f) return 'Autre'
  return FAMILIES[f]?.label ?? f.charAt(0).toUpperCase() + f.slice(1)
}
export function familyEmoji(f: string | null): string {
  return (f && FAMILIES[f]?.emoji) || '🍽️'
}

export const SEASON_LABEL: Record<string, string> = { printemps: 'Printemps', ete: 'Été', automne: 'Automne', hiver: 'Hiver' }

export const STARCHES = ['riz', 'pâtes', 'pommes de terre', 'patate douce', 'semoule', 'boulgour', 'polenta', 'gnocchis', 'nouilles', 'sarrasin', 'orge', 'épeautre', 'pain', 'tortillas', 'lentilles', 'haricots', 'légumineuses', 'pâte', 'aucun']

// ---------------------------------------------------------------------------
// Équipement de cuisine (hors plaques, casseroles et poêles, qu'on suppose toujours là)
// ---------------------------------------------------------------------------
export const EQUIPMENT: { id: string; label: string; emoji: string }[] = [
  { id: 'four', label: 'Four', emoji: '🔥' },
  { id: 'micro-ondes', label: 'Micro-ondes', emoji: '📡' },
  { id: 'mixeur', label: 'Mixeur ou blender', emoji: '🌀' },
  { id: 'batteur', label: 'Batteur électrique', emoji: '🥚' },
  { id: 'robot', label: 'Robot pâtissier', emoji: '🍥' },
  { id: 'cocotte-minute', label: 'Cocotte-minute', emoji: '♨️' },
  { id: 'cuiseur-riz', label: 'Cuiseur à riz', emoji: '🍚' },
  { id: 'friteuse-air', label: 'Friteuse sans huile', emoji: '🍟' },
  { id: 'gaufrier', label: 'Gaufrier', emoji: '🧇' },
  { id: 'crepiere', label: 'Crêpière', emoji: '🥞' },
  { id: 'raclette', label: 'Appareil à raclette', emoji: '🧀' },
  { id: 'plancha', label: 'Plancha', emoji: '🍢' },
]
export const equipmentLabel = (id: string) => EQUIPMENT.find((e) => e.id === id)?.label ?? id
export const equipmentEmoji = (id: string) => EQUIPMENT.find((e) => e.id === id)?.emoji ?? '🔧'

const EQUIPMENT_WORDS: [string, RegExp][] = [
  ['four', /\bfour\b|enfourn|préchauff|\d+\s*°\s*C|gratiner|th\.\s*\d/i],
  ['micro-ondes', /micro-?ondes?/i],
  ['mixeur', /\bmix(er|ez|eur)\b|blender/i],
  ['batteur', /batteur|fouet électrique|batte[rz].*(neige|mousse)|en neige/i],
  ['cocotte-minute', /cocotte-minute|autocuiseur|sous pression/i],
  ['gaufrier', /gaufrier/i],
  ['crepiere', /crêpière/i],
  ['raclette', /appareil à raclette/i],
  ['plancha', /plancha/i],
  ['friteuse-air', /friteuse (sans huile|à air)|air ?fryer/i],
]

/** Appareils repérés dans le texte des étapes. */
export function detectEquipment(steps: string[]): string[] {
  const text = steps.join(' ')
  return EQUIPMENT_WORDS.filter(([, re]) => re.test(text)).map(([id]) => id)
}

/** La recette est-elle faisable avec notre équipement ? null = équipement pas encore renseigné : tout est permis. */
export function canMake(r: { equipment?: string[] | null }, owned: string[] | null | undefined): boolean {
  if (!owned) return true
  return (r.equipment ?? []).every((e) => owned.includes(e))
}
