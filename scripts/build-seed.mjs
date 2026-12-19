// Valide les données de départ et génère :
//  - src/seed/seed.json  (mode démo hors ligne de l'app)
//  - supabase/seed.sql   (à exécuter une fois dans Supabase, après schema.sql)
import { readFileSync, writeFileSync } from 'node:fs'
import { INGREDIENTS as RAW_INGREDIENTS } from '../data/ingredients.mjs'
import { NUTRITION } from '../data/nutrition.mjs'
import { VIANDE } from '../data/recipes-viande.mjs'
import { POISSON } from '../data/recipes-poisson.mjs'
import { VEGE } from '../data/recipes-vege.mjs'
import { VIANDE_2 } from '../data/recipes-viande-2.mjs'
import { POISSON_2 } from '../data/recipes-poisson-2.mjs'
import { VEGE_2 } from '../data/recipes-vege-2.mjs'
import { RAPIDES } from '../data/recipes-rapides.mjs'
import { REWRITE_VIANDE } from '../data/rewrites-viande.mjs'
import { REWRITE_POISSON } from '../data/rewrites-poisson.mjs'
import { REWRITE_VEGE } from '../data/rewrites-vege.mjs'

// Appareils (même liste que src/lib/meta.ts)
const EQUIPMENT_WORDS = [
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
const detectEquipment = (steps) => EQUIPMENT_WORDS.filter(([, re]) => re.test(steps.join(' '))).map(([id]) => id)

const errors = []
// Valeurs nutritionnelles : obligatoires pour chaque ingrédient de départ
const INGREDIENTS = RAW_INGREDIENTS.map((i) => {
  const n = NUTRITION[i.id]
  if (!n) { errors.push(`Ingrédient ${i.id} : valeurs nutritionnelles manquantes (data/nutrition.mjs)`); return i }
  const [kcal, protein, carbs, fat, fiber, group, unitWeight] = n
  if (i.unit === 'piece' && !unitWeight && unitWeight !== 0) errors.push(`Ingrédient ${i.id} : poids d'une pièce manquant pour la nutrition`)
  const atwater = protein * 4 + carbs * 4 + fat * 9 + fiber * 2
  if (kcal > 0 && Math.abs(atwater - kcal) > Math.max(40, kcal * 0.25) && !['boisson', 'epice', 'condiment', 'sucre'].includes(group)) errors.push(`Ingrédient ${i.id} : ${kcal} kcal incohérent avec les macros (${Math.round(atwater)})`)
  return { ...i, nutr: { kcal, protein_g: protein, carbs_g: carbs, fat_g: fat, fiber_g: fiber, unit_weight: unitWeight ?? null, food_group: group } }
})
for (const id of Object.keys(NUTRITION)) if (!RAW_INGREDIENTS.some((i) => i.id === id)) errors.push(`data/nutrition.mjs : ${id} n'est pas au catalogue`)
// Fiches d'origine réécrites (étapes détaillées, astuces) : mêmes ingrédients
const REWRITES = { ...REWRITE_VIANDE, ...REWRITE_POISSON, ...REWRITE_VEGE }
const ALL_ORIGINAL = [...VIANDE, ...POISSON, ...VEGE]
for (const slug of Object.keys(REWRITES)) if (!ALL_ORIGINAL.some((r) => r.slug === slug)) errors.push(`Réécriture : fiche inconnue ${slug}`)
for (const r of ALL_ORIGINAL) if (!REWRITES[r.slug]) errors.push(`Réécriture manquante : ${r.slug}`)
const rw = (r) => (REWRITES[r.slug] ? { ...r, ...REWRITES[r.slug], rest_min: REWRITES[r.slug].rest ?? r.rest_min } : r)
const recipes = [...VIANDE, ...VIANDE_2, ...POISSON, ...POISSON_2, ...VEGE, ...VEGE_2, ...RAPIDES].map(rw).map(({ rest, ...r }) => ({ ...r, equipment: r.equipment ?? detectEquipment(r.steps) }))
const byId = new Map(INGREDIENTS.map((i) => [i.id, i]))

// Aliments interdits (voir cahier des charges) : on vérifie les noms et les textes.
const FORBIDDEN = [/poivron/i, /truffe/i, /\bfoie\b/i, /rognon/i, /g[ée]sier/i, /tripe/i, /\bboudin\b/i,
  /andouill/i, /\bcœur\b|\bcoeur\b/i, /cervelle/i, /\blangue\b/i, /ris de veau/i, /quinoa/i, /risotto/i, /endive/i]
// Produits laitiers : seuls les fromages, le lait sans lactose, la crème de riz et le yaourt au soja sont permis.
const DAIRY = [/\bbeurre\b(?! de cacahu)/i, /crème(?! de riz)/i, /yaourt(?! au soja)/i, /\blait\b(?! (sans lactose|de coco))/i, /ricotta|mascarpone|fromage blanc|faisselle/i]

// Familles, féculents et saisons : mêmes listes que src/lib/meta.ts (l'algorithme de menus s'en sert)
const metaSrc = readFileSync(new URL('../src/lib/meta.ts', import.meta.url), 'utf8')
const famBlock = metaSrc.slice(metaSrc.indexOf('export const FAMILIES'), metaSrc.indexOf('export function familyLabel'))
const FAMILY_IDS = new Set([...famBlock.matchAll(/^\s+'?([a-z-]+)'?: \{ label/gm)].map((m) => m[1]))
const STARCH_LIST = new Set([...metaSrc.match(/export const STARCHES = \[([^\]]+)\]/)[1].matchAll(/'([^']+)'/g)].map((m) => m[1]))
const SEASON_IDS = new Set(['printemps', 'ete', 'automne', 'hiver'])
const seen = new Set()
for (const r of recipes) {
  if (seen.has(r.slug)) errors.push(`Slug en double : ${r.slug}`)
  seen.add(r.slug)
  for (const it of r.ingredients) {
    const ing = byId.get(it.ingredient_id)
    if (!ing) { errors.push(`${r.title} : ingrédient inconnu "${it.ingredient_id}"`); continue }
    if (it.unit && ['cs', 'cc', 'pincee'].includes(it.unit) && ing.unit === 'piece') errors.push(`${r.title} : ${ing.id} en cuillère alors qu'il se compte à la pièce`)
  }
  const text = [r.title, ...r.steps].join(' ')
  for (const re of FORBIDDEN) if (re.test(text)) errors.push(`${r.title} : mot interdit (${re})`)
  if (!['viande', 'poisson', 'vegetarien'].includes(r.category)) errors.push(`${r.title} : catégorie ${r.category}`)
  if (!FAMILY_IDS.has(r.family)) errors.push(`${r.title} : famille inconnue ${r.family}`)
  if (!STARCH_LIST.has(r.starch)) errors.push(`${r.title} : féculent inconnu ${r.starch}`)
  if (!r.seasons.length || r.seasons.some((x) => !SEASON_IDS.has(x))) errors.push(`${r.title} : saisons ${r.seasons}`)
  if (r.steps.length < 3) errors.push(`${r.title} : moins de 3 étapes`)
}
// Quantités par part : repère les erreurs de saisie (un zéro de trop, une boîte au lieu de grammes…).
// Les fiches sont pour 4 parts ; les bornes sont larges, elles ne visent que l'anormal.
const MEAT = new Set(['viande-rouge', 'volaille', 'porc', 'charcuterie', 'poisson-maigre', 'poisson-gras', 'fruits-de-mer'])
const DRY_STARCH = new Set(['feculent', 'cereale-complete'])
const portionGrams = (it, ing) => {
  if (it.quantity === null) return 0
  const unit = it.unit ?? ing.unit
  const cc = ing.ccG ?? 5
  const g = unit === 'cc' ? it.quantity * cc : unit === 'cs' ? it.quantity * cc * 3 : unit === 'pincee' ? it.quantity * 0.5
    : unit === 'piece' ? it.quantity * (ing.nutr?.unit_weight ?? 100) : it.quantity
  return g / 4
}
const PORTION_LIMITS = [
  // [libellé, filtre sur l'ingrédient, maximum par part en g ou ml]
  ['viande ou poisson', (i) => MEAT.has(i.nutr?.food_group), 450], // moules avec coquilles, travers avec os
  ['féculents secs', (i) => DRY_STARCH.has(i.nutr?.food_group) && i.unit === 'g' && (i.nutr?.kcal ?? 0) > 300, 150],
  ['légumineuses', (i) => i.nutr?.food_group === 'legumineuse', 220],
  ['huile', (i) => i.id.startsWith('huile'), 30],
  ['fromage', (i) => i.nutr?.food_group === 'fromage', 120],
  ['sel', (i) => i.id === 'sel', 3],
  ['épices', (i) => i.nutr?.food_group === 'epice', 8], // goulash : 2 c. à soupe de paprika
]
for (const r of recipes) {
  const sums = new Map()
  let kcal = 0
  for (const it of r.ingredients) {
    const ing = byId.get(it.ingredient_id)
    if (!ing?.nutr) continue
    const g = portionGrams(it, ing)
    kcal += (ing.nutr.kcal * g) / 100
    for (const [label, test] of PORTION_LIMITS) if (test(ing)) sums.set(label, (sums.get(label) ?? 0) + g)
  }
  for (const [label, , max] of PORTION_LIMITS) if ((sums.get(label) ?? 0) > max) errors.push(`${r.title} : ${Math.round(sums.get(label))} g par part (${label}), au-delà de ${max} g`)
  if (kcal < 350 || kcal > 1100) errors.push(`${r.title} : ${Math.round(kcal)} kcal par part, hors de 350 à 1 100 kcal`)
}
// Recettes rapides : 30 min au plus, préparation et cuisson comprises (limite des dîners de semaine)
for (const r of RAPIDES) if (r.prep_min + r.cook_min > 30) errors.push(`${r.title} : ${r.prep_min + r.cook_min} min, trop long pour une recette rapide`)
for (const i of INGREDIENTS) {
  for (const re of FORBIDDEN) if (re.test(i.name)) errors.push(`Ingrédient ${i.id} : mot interdit (${re})`)
  const name = i.name.replace(/\(sans beurre\)|\(sans lactose\)|.*sans lactose.*/g, '')
  for (const re of DAIRY) if (re.test(name)) errors.push(`Ingrédient ${i.id} : produit laitier non permis (${re})`)
}

if (errors.length) { console.error(errors.join('\n')); process.exit(1) }

const toRow = (i) => ({ id: i.id, name: i.name, aisle: i.aisle, unit: i.unit, price: i.price, pack_size: i.pack, pack_label: i.packLabel,
  is_staple: i.staple, is_seasoning: i.seasoning, plural_name: i.plural, piece_singular: i.piece?.[0] ?? null, piece_plural: i.piece?.[1] ?? null, grams_per_cc: i.ccG, ...i.nutr })
const seed = { ingredients: INGREDIENTS.map(toRow), recipes }
writeFileSync(new URL('../src/seed/seed.json', import.meta.url), JSON.stringify(seed))

// --- SQL ---
const q = (v) => v === null || v === undefined ? 'null' : typeof v === 'number' ? String(v) : typeof v === 'boolean' ? String(v) : `'${String(v).replace(/'/g, "''")}'`
const arr = (a) => `array[${a.map(q).join(', ')}]::text[]`
const NUTR_COLS = ['kcal', 'protein_g', 'carbs_g', 'fat_g', 'fiber_g', 'unit_weight', 'food_group']
let sql = `-- Données de départ cook4me : ${INGREDIENTS.length} ingrédients et ${recipes.length} recettes.\n-- Généré par scripts/build-seed.mjs. À exécuter après schema.sql. Peut être relancé sans doublon.\n\nbegin;\n\n`
sql += `insert into ingredients (id, name, aisle, unit, price, pack_size, pack_label, is_staple, is_seasoning, plural_name, piece_singular, piece_plural, grams_per_cc, ${NUTR_COLS.join(', ')}) values\n`
sql += INGREDIENTS.map((i) => `  (${[i.id, i.name, i.aisle, i.unit, i.price, i.pack, i.packLabel, i.staple, i.seasoning, i.plural, i.piece?.[0] ?? null, i.piece?.[1] ?? null, i.ccG, ...NUTR_COLS.map((c) => i.nutr?.[c] ?? null)].map(q).join(', ')})`).join(',\n')
// Les prix et formats restent ceux du foyer ; seules les valeurs nutritionnelles sont mises à jour
sql += `\non conflict (id) do update set ${NUTR_COLS.map((c) => `${c} = excluded.${c}`).join(', ')};\n\n`
const recipeSql = (r) => {
  let s = `insert into recipes (slug, kind, title, category, family, starch, seasons, servings, prep_min, cook_min, rest_min, lunchbox, reheats, vessel, equipment, steps, tips, is_seed)\nvalues (${[r.slug, 'recette', r.title, r.category, r.family, r.starch].map(q).join(', ')}, ${arr(r.seasons)}, 4, ${r.prep_min}, ${r.cook_min}, ${q(r.rest_min)}, ${r.lunchbox}, ${r.reheats}, ${q(r.vessel)}, ${arr(r.equipment)}, ${q(JSON.stringify(r.steps))}::jsonb, ${q(r.tips)}, true)\non conflict (slug) do nothing;\n`
  s += `insert into recipe_ingredients (recipe_id, position, ingredient_id, quantity, unit, note)\nselect id, v.position, v.ingredient_id, v.quantity, v.unit, v.note from recipes, (values\n`
  s += r.ingredients.map((it, n) => `  (${n}, ${q(it.ingredient_id)}, ${it.quantity === null ? 'null::numeric' : it.quantity + '::numeric'}, ${q(it.unit)}, ${q(it.note)})`).join(',\n')
  s += `\n) as v(position, ingredient_id, quantity, unit, note)\nwhere recipes.slug = ${q(r.slug)} and not exists (select 1 from recipe_ingredients ri where ri.recipe_id = recipes.id);\n\n`
  return s
}
for (const r of recipes) sql += recipeSql(r)
sql += 'commit;\n'
writeFileSync(new URL('../supabase/seed.sql', import.meta.url), sql)
// (mise-a-jour-2.sql n'est plus régénéré : il correspond à l'ancienne base de départ)

// Mise à jour 6 : nutrition, nouvelles fiches, fiches de départ réécrites.
// Une fiche de départ n'est réécrite que si ses étapes sont encore celles d'origine (jamais modifiée dans l'app).
const V1_STEPS = JSON.parse(readFileSync(new URL('../data/seed-v1-steps.json', import.meta.url), 'utf8'))
const unchanged = (slug) => `slug = ${q(slug)} and is_seed and steps = ${q(JSON.stringify(V1_STEPS[slug]))}::jsonb`
let m6 = readFileSync(new URL('../supabase/migrations/006_nutrition_bibliotheque.sql', import.meta.url), 'utf8')
m6 += `\n-- Ingrédients (valeurs nutritionnelles) et fiches de départ : ${INGREDIENTS.length} ingrédients, ${recipes.length} recettes\nbegin;\n\n`
const rewritten = recipes.filter((r) => V1_STEPS[r.slug] && JSON.stringify(V1_STEPS[r.slug]) !== JSON.stringify(r.steps))
m6 += '-- Fiches de départ réécrites : on retire leurs anciens ingrédients si la fiche n\'a pas été modifiée\n'
for (const r of rewritten) m6 += `delete from recipe_ingredients where recipe_id in (select id from recipes where ${unchanged(r.slug)});\n`
m6 += '\n' + sql.slice(sql.indexOf('insert into ingredients'), sql.lastIndexOf('commit;'))
m6 += '-- Nouveau contenu des fiches de départ non modifiées\n'
for (const r of rewritten) {
  m6 += `update recipes set family = ${q(r.family)}, starch = ${q(r.starch)}, seasons = ${arr(r.seasons)}, prep_min = ${r.prep_min}, cook_min = ${r.cook_min}, rest_min = ${q(r.rest_min)}, lunchbox = ${r.lunchbox}, reheats = ${r.reheats}, vessel = ${q(r.vessel)}, equipment = ${arr(r.equipment)}, steps = ${q(JSON.stringify(r.steps))}::jsonb where ${unchanged(r.slug)};\n`
}
m6 += '\n-- Astuces : ajoutées à toutes les fiches de départ qui n\'en ont pas\n'
for (const r of recipes) if (r.tips) m6 += `update recipes set tips = ${q(r.tips)} where slug = ${q(r.slug)} and is_seed and tips is null;\n`
m6 += '\ncommit;\n'
writeFileSync(new URL('../supabase/mise-a-jour-6.sql', import.meta.url), `-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.\n-- Indépendant de la mise à jour 5 : les deux peuvent être lancées dans n'importe quel ordre.\n\n${m6}`)
// Mise à jour 7 : recettes rapides (30 min au plus). Ajoute les ingrédients qui leur manquent et les fiches, sans rien modifier d'autre.
const rapidSlugs = new Set(RAPIDES.map((r) => r.slug))
const rapidRecipes = recipes.filter((r) => rapidSlugs.has(r.slug))
const rapidIngIds = new Set(rapidRecipes.flatMap((r) => r.ingredients.map((it) => it.ingredient_id)))
const rapidIngs = INGREDIENTS.filter((i) => rapidIngIds.has(i.id))
let m7 = `-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.\n-- À lancer après la mise à jour 6 (valeurs nutritionnelles).\n-- ${rapidRecipes.length} recettes rapides de 30 min au plus, et les ingrédients qui leur manquent.\n\nbegin;\n\n`
m7 += `insert into ingredients (id, name, aisle, unit, price, pack_size, pack_label, is_staple, is_seasoning, plural_name, piece_singular, piece_plural, grams_per_cc, ${NUTR_COLS.join(', ')}) values\n`
m7 += rapidIngs.map((i) => `  (${[i.id, i.name, i.aisle, i.unit, i.price, i.pack, i.packLabel, i.staple, i.seasoning, i.plural, i.piece?.[0] ?? null, i.piece?.[1] ?? null, i.ccG, ...NUTR_COLS.map((c) => i.nutr?.[c] ?? null)].map(q).join(', ')})`).join(',\n')
m7 += '\non conflict (id) do nothing;\n\n'
for (const r of rapidRecipes) m7 += recipeSql(r)
m7 += 'commit;\n'
writeFileSync(new URL('../supabase/mise-a-jour-7.sql', import.meta.url), m7)
// Mise à jour 3 : équipement des recettes de départ (ne touche pas aux recettes modifiées à la main)
let m3 = readFileSync(new URL('../supabase/migrations/003_equipement.sql', import.meta.url), 'utf8')
m3 += '\n-- Appareils nécessaires pour les recettes de départ\nbegin;\n'
for (const r of recipes) if (r.equipment.length) m3 += `update recipes set equipment = ${arr(r.equipment)} where slug = ${q(r.slug)} and is_seed and equipment = '{}';\n`
m3 += 'commit;\n'
writeFileSync(new URL('../supabase/mise-a-jour-3.sql', import.meta.url), `-- À coller en entier dans Supabase > SQL Editor, puis Run. Peut être relancé sans risque.\n\n${m3}`)
const counts = recipes.reduce((a, r) => ({ ...a, [r.category]: (a[r.category] || 0) + 1 }), {})
console.log(`OK : ${INGREDIENTS.length} ingrédients, ${recipes.length} recettes`, counts, 'équipement :', recipes.filter((r) => r.equipment.length).length)
