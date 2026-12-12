import { NavLink } from 'react-router-dom'

const TABS = [
  { to: '/', label: 'Recettes', icon: '📖', end: true },
  { to: '/gateaux', label: 'Gâteaux', icon: '🍰' },
  { to: '/favoris', label: 'Favoris', icon: '♥' },
  { to: '/nouvelle', label: 'Ajouter', icon: '＋' },
  { to: '/reglages', label: 'Réglages', icon: '⚙️' },
]

export function TabBar() {
  return (
    <nav className="tabbar">
      {TABS.map((t) => (
        <NavLink key={t.to} to={t.to} end={t.end} className={({ isActive }) => (isActive ? 'on' : '')}>
          <span className="icon">{t.icon}</span>
          <span>{t.label}</span>
        </NavLink>
      ))}
    </nav>
  )
}
