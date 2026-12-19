import { describe, expect, it } from 'vitest'
import { formatPacks, formatQuantity, scaleQuantity, recipeCost, vesselNote } from '../src/lib/quantities'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'

const ings = seed.ingredients as Ingredient[]
const map = new Map(ings.map((i) => [i.id, i]))
const recipes = seed.recipes.map((r) => ({ ...r, servings: 4 })) as unknown as Recipe[]

describe('arrondis des portions', () => {
  it('ne change rien à 4 portions', () => {
    expect(scaleQuantity(0.5, 'piece', 1)).toBe(0.5)
    expect(scaleQuantity(37, 'g', 1)).toBe(37)
  })
  it('arrondit les pièces à l’unité supérieure', () => {
    expect(scaleQuantity(3, 'piece', 6 / 4)).toBe(5) // 4,5 œufs -> 5
    expect(scaleQuantity(1, 'piece', 2 / 4)).toBe(1) // jamais 0
    expect(scaleQuantity(0.5, 'piece', 6 / 4)).toBe(1) // ½ citron -> 1 (0,75 arrondi au demi supérieur)
  })
  it('arrondit les grammes à 5 ou 10 g', () => {
    expect(scaleQuantity(30, 'g', 6 / 4)).toBe(45)
    expect(scaleQuantity(15, 'g', 2 / 4)).toBe(10) // 7,5 -> 10
    expect(scaleQuantity(600, 'g', 6 / 4)).toBe(900)
    expect(scaleQuantity(250, 'g', 6 / 4)).toBe(380) // 375 -> 380
    expect(scaleQuantity(130, 'g', 3 / 4)).toBe(100) // 97,5 -> 100
  })
  it('augmente moins le sel et les épices', () => {
    const spice = scaleQuantity(2, 'cc', 2, true)!
    expect(spice).toBeLessThan(4)
    expect(spice).toBe(3.5)
    expect(scaleQuantity(1, 'pincee', 2)).toBe(2)
    expect(scaleQuantity(2, 'cs', 2)).toBe(4) // l'huile suit la proportion
  })
  it('affiche joliment', () => {
    expect(formatQuantity(1200, 'g')).toBe('1,2 kg')
    expect(formatQuantity(200, 'ml')).toBe('20 cl')
    expect(formatQuantity(0.5, 'cc')).toBe('½ c. à café')
    expect(formatQuantity(2, 'piece', map.get('ail'))).toBe('2 gousses')
    expect(formatQuantity(1.5, 'cs')).toBe('1 ½ c. à soupe')
  })
  it('précise la taille des boîtes de conserve à acheter', () => {
    expect(formatPacks(3, map.get('haricots-rouges')!)).toBe('3 boîtes de 400 g (250 g égouttés)')
    expect(formatPacks(1, map.get('mais')!)).toBe('1 boîte de 285 g')
    expect(formatPacks(2, map.get('persil')!)).toBeNull() // « botte » : rien à ajouter
    expect(formatPacks(2, map.get('citron')!)).toBeNull()
  })
  it('signale un plat plus grand, sans toucher au temps', () => {
    expect(vesselNote('plat à gratin', 4, 8)).toMatch(/plus grand.*ne changent pas/)
    expect(vesselNote('plat à gratin', 4, 4)).toBeNull()
  })
})

describe('base de recettes', () => {
  it('contient environ 100 recettes bien réparties', () => {
    expect(recipes.length).toBeGreaterThanOrEqual(95)
    const by = (c: string) => recipes.filter((r) => r.category === c).length
    expect(by('viande')).toBeGreaterThan(25)
    expect(by('poisson')).toBeGreaterThan(20)
    expect(by('vegetarien')).toBeGreaterThan(25)
  })
  it('tient le budget : coût moyen proche de 100 € / 7 recettes', () => {
    const costs = recipes.map((r) => recipeCost(r, map).total)
    const avg = costs.reduce((a, b) => a + b, 0) / costs.length
    expect(avg).toBeGreaterThan(8)
    expect(avg).toBeLessThan(15)
    // Aucune recette seule ne doit faire exploser le plafond de 120 €
    for (const [i, c] of costs.entries()) expect(c, recipes[i].title).toBeLessThan(26)
  })
  it('a un prix pour chaque ingrédient', () => {
    for (const r of recipes) expect(recipeCost(r, map).unknown, r.title).toEqual([])
  })
  it('n’a que des recettes qui tiennent jusqu’au déjeuner du lendemain, avec des étapes', () => {
    for (const r of recipes) {
      // reheats = false : plat froid (salade complète), qui se mange tel quel en boîte à lunch
      expect(r.lunchbox, r.title).toBe(true)
      if (!r.reheats) expect(['salade', 'bol'], r.title).toContain(r.family)
      expect(r.steps.length, r.title).toBeGreaterThanOrEqual(3)
    }
  })
})

describe('exclusions demandées', () => {
  it('pas de quinoa, de risotto ni d’endives', () => {
    for (const r of recipes) {
      expect(JSON.stringify(r).toLowerCase(), r.title).not.toMatch(/quinoa|risotto|endive/)
    }
  })
})
