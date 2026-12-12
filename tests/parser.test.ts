import { describe, expect, it } from 'vitest'
import { parseIngredientLine, parseRecipeText, matchIngredient } from '../src/lib/parser'
import seed from '../src/seed/seed.json'
import type { Ingredient } from '../src/lib/types'

const ings = seed.ingredients as Ingredient[]

describe('lecture des lignes d’ingrédients', () => {
  it('comprend les unités courantes', () => {
    expect(parseIngredientLine('- 200 g de farine')).toMatchObject({ quantity: 200, unit: 'g', name: 'farine' })
    expect(parseIngredientLine('1,2 kg de butternut')).toMatchObject({ quantity: 1200, unit: 'g' })
    expect(parseIngredientLine('20 cl de crème de riz')).toMatchObject({ quantity: 200, unit: 'ml', name: 'crème de riz' })
    expect(parseIngredientLine('2 c. à soupe d’huile d’olive')).toMatchObject({ quantity: 2, unit: 'cs' })
    expect(parseIngredientLine('1 cuillère à café de cumin')).toMatchObject({ quantity: 1, unit: 'cc', name: 'cumin' })
    expect(parseIngredientLine('3 gousses d’ail')).toMatchObject({ quantity: 3, unit: null, name: 'ail' })
    expect(parseIngredientLine('½ citron')).toMatchObject({ quantity: 0.5, name: 'citron' })
    expect(parseIngredientLine('Sel, poivre')).toMatchObject({ quantity: null })
  })
  it('relie au catalogue', () => {
    expect(matchIngredient('oignons', ings)?.id).toBe('oignon')
    expect(matchIngredient('lardons fumés', ings)?.id).toBe('lardons')
    expect(matchIngredient('lait de coco', ings)?.id).toBe('lait-coco')
    expect(matchIngredient('carottes', ings)?.id).toBe('carotte')
    expect(matchIngredient('œufs', ings)?.id).toBe('oeuf')
    expect(matchIngredient('comté râpé', ings)?.id).toBe('comte')
  })
})

describe('texte collé', () => {
  const text = `Gratin de courge au comté
Pour 6 personnes
Préparation : 20 min
Cuisson : 1 h 10
Ingrédients
- 1,5 kg de courge butternut
- 3 gousses d'ail
- 6 œufs
- 150 g de comté râpé
- 2 c. à soupe d'huile d'olive
- 1 pincée de muscade
- 1 botte de persil
- 100 g de graines de courge
Préparation
1. Préchauffer le four à 180 °C.
2. Couper la courge en dés.
3. Mélanger et enfourner 1 h 10.`
  const p = parseRecipeText(text, ings, 4)
  it('trouve le titre, les portions et les temps', () => {
    expect(p.title).toBe('Gratin de courge au comté')
    expect(p.servingsFound).toBe(6)
    expect(p.prep_min).toBe(20)
    expect(p.cook_min).toBe(70)
  })
  it('ramène à 4 portions avec les arrondis', () => {
    const get = (id: string) => p.ingredients.find((i) => i.ingredient_id === id)
    expect(get('butternut')?.quantity).toBe(1000)
    expect(get('ail')?.quantity).toBe(2)
    expect(get('oeuf')?.quantity).toBe(4)
    expect(get('comte')?.quantity).toBe(100)
    expect(get('huile-olive')).toMatchObject({ unit: 'cs' })
    expect(p.unmatched.some((l) => /graines/.test(l))).toBe(true)
    expect(p.steps).toHaveLength(3)
    expect(p.steps[0]).toBe('Préchauffer le four à 180 °C.')
  })
})

describe('gâteau collé', () => {
  it('garde les quantités et le nombre de parts', () => {
    const p = parseRecipeText(`Fondant au chocolat\nPour 8 parts\nIngrédients\n200 g de chocolat noir\n150 g de beurre\n4 œufs\n100 g de sucre\nPréparation\nFaire fondre le chocolat.`, ings, null)
    expect(p.servingsFound).toBe(8)
    expect(p.ingredients.find((i) => i.ingredient_id === 'chocolat-noir')?.quantity).toBe(200)
    expect(p.ingredients.find((i) => i.ingredient_id === 'oeuf')?.quantity).toBe(4)
    expect(p.ingredients.find((i) => i.ingredient_id === 'beurre-sans-lactose')?.quantity).toBe(150)
  })
})
