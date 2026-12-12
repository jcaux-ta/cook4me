import { describe, expect, it } from 'vitest'
import { resolveProduct, suggestProducts } from '../src/components/ProductInput'
import { matchIngredient } from '../src/lib/parser'
import seed from '../src/seed/seed.json'
import type { Ingredient } from '../src/lib/types'

const cat = seed.ingredients as Ingredient[]

describe('saisie de produit', () => {
  it('reconnaît la crème de riz tapée sans « (cuisine) »', () => {
    expect(resolveProduct('crème de riz', cat, matchIngredient)?.id).toBe('creme-riz')
    expect(resolveProduct('Creme de riz', cat, matchIngredient)?.id).toBe('creme-riz')
    expect(resolveProduct('Crème de riz (cuisine)', cat, matchIngredient)?.id).toBe('creme-riz')
  })
  it('propose les produits qui commencent par ce qu’on tape', () => {
    const names = suggestProducts('Pomm', cat).map((i) => i.name)
    expect(names).toContain('Pommes de terre')
    expect(names).toContain('Pomme')
    expect(suggestProducts('creme', cat).map((i) => i.id)).toContain('creme-riz')
    expect(suggestProducts('riz', cat).map((i) => i.id)).toEqual(expect.arrayContaining(['riz', 'riz-rond', 'creme-riz']))
    expect(suggestProducts('', cat)).toEqual([])
  })
})
