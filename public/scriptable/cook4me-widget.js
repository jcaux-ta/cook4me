// cook4me : widget « menu du jour » pour Scriptable (iPhone)
// Midi : les restes du dîner de la veille · Ce soir : le plat du jour
// Lance le script une fois dans Scriptable pour te connecter, puis ajoute le widget sur l'écran d'accueil.
// Ton mot de passe n'est pas gardé : seul un jeton de connexion est rangé dans le trousseau de l'iPhone.

const SUPABASE_URL = 'https://yoelvayfyxcwuxygjtnx.supabase.co'
const SUPABASE_KEY = 'sb_publishable_dAnH0TbFVtyExkBQVN7AXw_3hw296Sn' // clé publique, faite pour être partagée
const APP_URL = 'https://cook4me-ten.vercel.app/'
const TOKEN_KEY = 'cook4me_refresh_token'

const C = {
  bg: new Color('#f7f1e8'), card: new Color('#fffaf3'), ink: new Color('#2b2420'),
  muted: new Color('#8a7d72'), accent: new Color('#c8553d'),
}
const DAYS = ['dimanche', 'lundi', 'mardi', 'mercredi', 'jeudi', 'vendredi', 'samedi']

// ---------------------------------------------------------------- dates
function iso(d) {
  const p = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`
}
function shift(d, n) { const x = new Date(d); x.setDate(x.getDate() + n); return x }

// ---------------------------------------------------------------- connexion
async function auth(body, grant) {
  const r = new Request(`${SUPABASE_URL}/auth/v1/token?grant_type=${grant}`)
  r.method = 'POST'
  r.headers = { apikey: SUPABASE_KEY, 'Content-Type': 'application/json' }
  r.body = JSON.stringify(body)
  const json = await r.loadJSON()
  if (!json.access_token) {
    const e = new Error(json.error_description || json.msg || 'Connexion refusée')
    e.refused = true
    throw e
  }
  Keychain.set(TOKEN_KEY, json.refresh_token)
  return json.access_token
}

async function login() {
  const a = new Alert()
  a.title = 'Connexion à cook4me'
  a.message = 'Les mêmes e-mail et mot de passe que dans l’app.'
  a.addTextField('E-mail')
  a.addSecureTextField('Mot de passe')
  a.addAction('Se connecter')
  a.addCancelAction('Annuler')
  if (await a.presentAlert() === -1) return null
  return auth({ email: a.textFieldValue(0).trim(), password: a.textFieldValue(1) }, 'password')
}

async function accessToken() {
  if (Keychain.contains(TOKEN_KEY)) {
    try {
      return await auth({ refresh_token: Keychain.get(TOKEN_KEY) }, 'refresh_token')
    } catch (e) {
      // Jeton refusé : il faut se reconnecter. Sans réseau, on réessaiera plus tard.
      if (!e.refused) throw e
      Keychain.remove(TOKEN_KEY)
    }
  }
  return config.runsInWidget ? null : login()
}

// ---------------------------------------------------------------- données
async function api(path, token) {
  const r = new Request(`${SUPABASE_URL}/rest/v1/${path}`)
  r.headers = { apikey: SUPABASE_KEY, Authorization: `Bearer ${token}` }
  const json = await r.loadJSON()
  if (!Array.isArray(json)) throw new Error(json.message || 'Lecture impossible')
  return json
}

async function loadDays(token, from, to) {
  const rows = await api(
    `menu_days?select=day,include_leftovers,servings,guests,recipe:recipes(id,title),menu:menus(no_cake,cake:recipes(id,title))` +
    `&day=gte.${from}&day=lte.${to}&order=day`, token)
  return new Map(rows.map((r) => [r.day, r]))
}

// ---------------------------------------------------------------- affichage
function label(stack, text) {
  const t = stack.addText(text.toUpperCase())
  t.font = Font.semiboldSystemFont(10)
  t.textColor = C.muted
}
function dish(stack, text, size, color) {
  const t = stack.addText(text)
  t.font = Font.boldSystemFont(size)
  t.textColor = color || C.ink
  t.lineLimit = 2
  t.minimumScaleFactor = 0.7
}

function build(state, family) {
  const w = new ListWidget()
  w.backgroundColor = C.bg
  w.setPadding(12, 14, 12, 14)
  w.url = APP_URL
  const big = family !== 'small'

  const head = w.addStack()
  const title = head.addText('🍲 cook4me')
  title.font = Font.semiboldSystemFont(11)
  title.textColor = C.accent
  head.addSpacer()
  const date = head.addText(`${DAYS[state.now.getDay()]} ${state.now.getDate()}`)
  date.font = Font.mediumSystemFont(11)
  date.textColor = C.muted
  w.addSpacer(8)

  if (state.error) {
    dish(w, state.error, 13, C.muted)
    w.addSpacer()
    return w
  }

  const today = state.days.get(iso(state.now))
  const yesterday = state.days.get(iso(shift(state.now, -1)))
  const tomorrow = state.days.get(iso(shift(state.now, 1)))

  if (!today && !yesterday) {
    dish(w, 'Pas de menu pour cette semaine.', 13, C.muted)
    const t = w.addText('Touche pour le préparer')
    t.font = Font.systemFont(11)
    t.textColor = C.accent
    w.addSpacer()
    return w
  }

  const lunch = yesterday && yesterday.include_leftovers && yesterday.recipe ? yesterday.recipe.title : null
  label(w, 'Midi')
  dish(w, lunch ? `Restes de ${lunch.charAt(0).toLowerCase()}${lunch.slice(1)}` : 'Libre', big ? 14 : 12, lunch ? C.ink : C.muted)
  w.addSpacer(6)
  label(w, 'Ce soir')
  dish(w, today && today.recipe ? today.recipe.title : 'Libre', big ? 16 : 13, today && today.recipe ? C.ink : C.muted)
  if (today && today.recipe) {
    w.url = `${APP_URL}#/recette/${today.recipe.id}`
    if (big && today.guests > 0) {
      const g = w.addText(`👥 ${today.servings} portions, on reçoit !`)
      g.font = Font.systemFont(11)
      g.textColor = C.accent
    }
  }

  if (big) {
    w.addSpacer(6)
    const row = w.addStack()
    row.spacing = 12
    const col = row.addStack()
    col.layoutVertically()
    label(col, 'Demain soir')
    const t = col.addText(tomorrow && tomorrow.recipe ? tomorrow.recipe.title : '—')
    t.font = Font.mediumSystemFont(12)
    t.textColor = C.ink
    t.lineLimit = 1
    const menu = (today || yesterday).menu
    if (menu && !menu.no_cake && menu.cake) {
      row.addSpacer()
      const c = row.addStack()
      c.layoutVertically()
      label(c, 'Gâteau')
      const ct = c.addText(`🍰 ${menu.cake.title}`)
      ct.font = Font.mediumSystemFont(12)
      ct.textColor = C.ink
      ct.lineLimit = 1
    }
  }
  w.addSpacer()
  return w
}

// ---------------------------------------------------------------- programme
const now = new Date()
const state = { now, days: new Map(), error: null }
try {
  const token = await accessToken()
  if (!token) state.error = 'Ouvre ce script dans Scriptable pour te connecter.'
  else state.days = await loadDays(token, iso(shift(now, -1)), iso(shift(now, 1)))
} catch (e) {
  state.error = `Oups : ${e.message}`
}

const widget = build(state, config.widgetFamily || 'medium')
// Mise à jour : juste après minuit, sinon toutes les heures
const midnight = shift(new Date(now.getFullYear(), now.getMonth(), now.getDate()), 1)
midnight.setMinutes(5)
widget.refreshAfterDate = new Date(Math.min(midnight.getTime(), now.getTime() + 60 * 60 * 1000))

if (config.runsInWidget) Script.setWidget(widget)
else await widget.presentMedium()
Script.complete()
