import { useEffect, useState } from 'react'
import { HashRouter, Route, Routes } from 'react-router-dom'
import type { Session } from '@supabase/supabase-js'
import { DataProvider, useData } from './data/DataContext'
import { TabBar } from './components/TabBar'
import { RecipesPage } from './pages/RecipesPage'
import { MenuPage } from './pages/MenuPage'
import { FridgePage } from './pages/FridgePage'
import { CoursesPage } from './pages/CoursesPage'
import { WidgetPage } from './pages/WidgetPage'
import { RecipeDetailPage } from './pages/RecipeDetailPage'
import { RecipeEditPage } from './pages/RecipeEditPage'
import { PricesPage } from './pages/PricesPage'
import { SettingsPage } from './pages/SettingsPage'
import { LoginPage } from './pages/LoginPage'
import { getSession, isDemo, supabase } from './lib/store'

function Shell({ email }: { email: string | null }) {
  const { loading, recipes, error } = useData()
  return (
    <>
      {isDemo && <div className="banner">Mode démo : données sur cet appareil uniquement</div>}
      {!isDemo && !loading && !error && recipes.length === 0 && (
        <div className="banner warn">Aucune donnée visible. Vérifie que ton e-mail est dans la table « members » et que seed.sql a été exécuté.</div>
      )}
      <main>
        <Routes>
          <Route path="/" element={<MenuPage />} />
          <Route path="/recettes" element={<RecipesPage key="recettes" />} />
          <Route path="/frigo" element={<FridgePage />} />
          <Route path="/courses" element={<CoursesPage />} />
          <Route path="/widget" element={<WidgetPage />} />
          <Route path="/gateaux" element={<RecipesPage key="gateaux" mode="gateaux" />} />
          <Route path="/gateaux/nouveau" element={<RecipeEditPage key="new-cake" kind="gateau" />} />
          <Route path="/favoris" element={<RecipesPage key="favoris" mode="favoris" />} />
          <Route path="/nouvelle" element={<RecipeEditPage key="new" />} />
          <Route path="/recette/:id" element={<RecipeDetailPage />} />
          <Route path="/recette/:id/modifier" element={<RecipeEditPage />} />
          <Route path="/prix" element={<PricesPage />} />
          <Route path="/reglages" element={<SettingsPage email={email} />} />
        </Routes>
      </main>
      <TabBar />
    </>
  )
}

export default function App() {
  const [session, setSession] = useState<Session | null>(null)
  const [ready, setReady] = useState(isDemo)

  useEffect(() => {
    if (!supabase) return
    getSession().then((s) => { setSession(s); setReady(true) })
    const { data } = supabase.auth.onAuthStateChange((_e, s) => setSession(s))
    return () => data.subscription.unsubscribe()
  }, [])

  if (!ready) return <div className="splash">🍲</div>
  if (!isDemo && !session) return <LoginPage onDone={() => getSession().then(setSession)} />

  return (
    <HashRouter>
      <DataProvider key={session?.user.id ?? 'demo'}>
        <Shell email={session?.user.email ?? null} />
      </DataProvider>
    </HashRouter>
  )
}
