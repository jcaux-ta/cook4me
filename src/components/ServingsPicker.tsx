interface Props {
  value: number
  onChange: (n: number) => void
  base: number
  unitLabel?: [string, string]
  shortcuts?: number[]
}

export function ServingsPicker({ value, onChange, base, unitLabel = ['portion', 'portions'], shortcuts = [2, 4, 6, 8] }: Props) {
  const set = (n: number) => onChange(Math.min(40, Math.max(1, n)))
  return (
    <div className="servings">
      <div className="servings-row">
        <button type="button" className="round" aria-label="Moins" onClick={() => set(value - 1)} disabled={value <= 1}>−</button>
        <div className="servings-value">
          <strong>{value}</strong> {value > 1 ? unitLabel[1] : unitLabel[0]}
          {value !== base && <button type="button" className="link small" onClick={() => set(base)}>revenir à {base}</button>}
        </div>
        <button type="button" className="round" aria-label="Plus" onClick={() => set(value + 1)}>+</button>
      </div>
      <div className="chips center">
        {shortcuts.map((n) => (
          <button type="button" key={n} className={`chip ${n === value ? 'on' : ''}`} onClick={() => set(n)}>{n}</button>
        ))}
      </div>
    </div>
  )
}
