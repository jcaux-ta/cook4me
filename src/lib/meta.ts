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
  risotto: { label: 'Risotto', emoji: '🍚' },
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
}

export function familyLabel(f: string | null): string {
  if (!f) return 'Autre'
  return FAMILIES[f]?.label ?? f.charAt(0).toUpperCase() + f.slice(1)
}
export function familyEmoji(f: string | null): string {
  return (f && FAMILIES[f]?.emoji) || '🍽️'
}

export const SEASON_LABEL: Record<string, string> = { printemps: 'Printemps', ete: 'Été', automne: 'Automne', hiver: 'Hiver' }

export const STARCHES = ['riz', 'pâtes', 'pommes de terre', 'patate douce', 'semoule', 'boulgour', 'quinoa', 'polenta', 'gnocchis', 'nouilles', 'lentilles', 'haricots', 'légumineuses', 'pâte', 'aucun']
