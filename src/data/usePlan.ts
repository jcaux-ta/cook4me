import { useMemo } from 'react'
import { useData } from './DataContext'
import { planOptions } from '../lib/store'
import { scaleFor } from '../lib/menu'

/** Réglages de la génération du menu, d'après les réglages enregistrés. */
export function usePlanOptions() {
  const { settings } = useData()
  return useMemo(() => planOptions(settings), [settings])
}

/** Parts du foyer et portions ajustées aux besoins (mêmes calculs pour le menu, les courses et les fiches). */
export function usePortionScale() {
  const { settings, ingredientMap } = useData()
  return useMemo(() => scaleFor(planOptions(settings), ingredientMap), [settings, ingredientMap])
}
