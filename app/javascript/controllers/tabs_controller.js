import { Controller } from "@hotwired/stimulus"

// Onglets de la boutique. Le rayon ouvert est gardé dans l'URL (`?rayon=licence`) :
// il survit au retour arrière et se partage.
export default class extends Controller {
  static targets = ["tab", "panel"]
  static ACTIVE = ["border-gray-900", "text-gray-900"]
  static INACTIVE = ["border-transparent", "text-gray-600", "hover:text-gray-900", "hover:border-gray-300"]

  connect() {
    const requested = new URLSearchParams(window.location.search).get("rayon")
    const first = this.tabTargets[0]?.dataset.tab
    this.showTab(this.tabTargets.some((tab) => tab.dataset.tab === requested) ? requested : first)
  }

  switch(event) {
    this.select(event.currentTarget)
  }

  // Flèches, Début et Fin : navigation clavier attendue d'une liste d'onglets.
  navigate(event) {
    const index = this.tabTargets.indexOf(event.currentTarget)
    const count = this.tabTargets.length
    const target = { ArrowRight: (index + 1) % count, ArrowLeft: (index - 1 + count) % count, Home: 0, End: count - 1 }[event.key]
    if (target === undefined) return

    event.preventDefault()
    this.tabTargets[target].focus()
    this.select(this.tabTargets[target])
  }

  select(tab) {
    this.showTab(tab.dataset.tab)
    const url = new URL(window.location.href)
    url.searchParams.set("rayon", tab.dataset.tab)
    window.history.replaceState(window.history.state, "", url)
  }

  showTab(name) {
    const { ACTIVE, INACTIVE } = this.constructor
    this.tabTargets.forEach((tab) => {
      const active = tab.dataset.tab === name
      tab.setAttribute("aria-selected", active)
      tab.tabIndex = active ? 0 : -1
      tab.classList.add(...(active ? ACTIVE : INACTIVE))
      tab.classList.remove(...(active ? INACTIVE : ACTIVE))
    })
    this.panelTargets.forEach((panel) => panel.classList.toggle("hidden", panel.dataset.panel !== name))
  }
}
