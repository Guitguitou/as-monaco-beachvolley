// Quand Turbo remplace un morceau de page, l'élément actif disparaît et le focus
// retombe en haut du document. On le rend à son équivalent dans le nouveau contenu.
let last = null
document.addEventListener("focusin", (event) => { last = event.target })

// Un bouton désactivé pendant l'envoi a déjà perdu le focus : on se fie au dernier
// élément actif, sauf si le focus est entre-temps parti ailleurs.
function owned(container) {
  const active = document.activeElement
  return Boolean(container && last && container.contains(last) && (active === document.body || container.contains(active)))
}

function restore(container, previous) {
  if (!container || document.activeElement !== document.body) return

  const links = [...container.querySelectorAll("a[href], button:not([disabled])")]
  const same = (attribute) => {
    const value = previous.getAttribute(attribute)
    return value && links.find((link) => link.getAttribute(attribute) === value)
  }
  const target = same("aria-label") || same("href") || container.querySelector("a[aria-current]") || links[0]
  target?.focus({ preventScroll: true })
}

const pending = new WeakMap()
document.addEventListener("turbo:before-frame-render", ({ target }) => {
  if (owned(target)) pending.set(target, last)
})
document.addEventListener("turbo:frame-render", ({ target }) => {
  const previous = pending.get(target)
  pending.delete(target)
  if (previous) restore(target, previous)
})

document.addEventListener("turbo:before-stream-render", (event) => {
  const id = event.target.getAttribute("target")
  if (!owned(document.getElementById(id))) return

  const previous = last
  const render = event.detail.render
  event.detail.render = async (stream) => {
    await render(stream)
    restore(document.getElementById(id), previous)
  }
})
