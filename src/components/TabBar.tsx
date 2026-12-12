import { NavLink } from 'react-router-dom'

const TABS = [
  { to: '/', label: 'Menu', icon: '🗓️', end: true },
  { to: '/recettes', label: 'Recettes', icon: '📖' },
  { to: '/courses', label: 'Courses', icon: '🛒' },
  { to: '/gateaux', label: 'Gâteaux', icon: '🍰' },
  { to: '/frigo', label: 'Frigo', icon: '🧊' },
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
