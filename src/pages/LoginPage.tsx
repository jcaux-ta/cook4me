import { useState } from 'react'
import { signIn } from '../lib/store'

export function LoginPage({ onDone }: { onDone: () => void }) {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [error, setError] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)
  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    setBusy(true)
    setError(null)
    try { await signIn(email.trim(), password); onDone() } catch (x) { setError((x as Error).message) } finally { setBusy(false) }
  }
  return (
    <div className="login">
      <div className="logo">🍲</div>
      <h1>cook4me</h1>
      <p className="muted">Nos recettes, nos menus, nos courses.</p>
      <form className="form" onSubmit={submit}>
        <label>E-mail<input type="email" autoComplete="username" required value={email} onChange={(e) => setEmail(e.target.value)} /></label>
        <label>Mot de passe<input type="password" autoComplete="current-password" required value={password} onChange={(e) => setPassword(e.target.value)} /></label>
        {error && <p className="error">{error}</p>}
        <button className="btn" disabled={busy}>{busy ? 'Connexion…' : 'Se connecter'}</button>
      </form>
    </div>
  )
}
