// Petit utilitaire pour écrire les recettes de départ de façon compacte.
const SEASONS = { P: 'printemps', E: 'ete', A: 'automne', H: 'hiver' }

export function slugify(s) {
  return s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
    .replace(/œ/g, 'oe').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
}

export function parseSeasons(code) {
  if (code === '*') return ['printemps', 'ete', 'automne', 'hiver']
  return [...code].map((c) => SEASONS[c])
}

// "id 2cs | note" -> { ingredient_id, quantity, unit, note }
export function parseIngredientToken(token) {
  const [main, note] = token.split('|').map((s) => s.trim())
  const m = main.match(/^([a-z0-9-]+)\s+(qs|[\d.]+)(cs|cc|pincee)?$|^([a-z0-9-]+)\s+(pincee)$/)
  if (!m) throw new Error(`Ingrédient illisible : "${token}"`)
  if (m[4]) return { ingredient_id: m[4], quantity: 1, unit: 'pincee', note: note || null }
  if (m[2] === 'qs') return { ingredient_id: m[1], quantity: null, unit: 'qs', note: note || null }
  return { ingredient_id: m[1], quantity: Number(m[2]), unit: m[3] || null, note: note || null }
}

export function R(title, category, family, starch, seasons, prep, cook, ingredients, steps, opts = {}) {
  return {
    slug: slugify(title), title, category, family, starch,
    seasons: parseSeasons(seasons), prep_min: prep, cook_min: cook,
    ingredients: ingredients.map(parseIngredientToken), steps,
    vessel: opts.vessel ?? null,
    equipment: opts.equipment ?? null, // sinon déduit des étapes
    lunchbox: opts.lunchbox ?? true, reheats: opts.reheats ?? true,
    rest_min: opts.rest ?? null,
    // Astuces, variantes, conservation : texte commun de la fiche, affiché sous les étapes
    // (différent de « Nos notes », propres à chaque foyer)
    tips: opts.tips ?? opts.notes ?? null,
  }
}
