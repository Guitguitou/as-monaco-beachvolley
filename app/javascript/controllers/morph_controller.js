import { Controller } from "@hotwired/stimulus"

// Le titre de la carte cliquée glisse jusqu'à celui de la fiche (View Transitions).
// Le nom n'est posé qu'au clic : une même session peut figurer deux fois dans la
// page, et deux éléments du même nom annuleraient la transition.
export default class extends Controller {
  static targets = ["title"]

  // Page restaurée depuis le cache de Turbo : la carte n'est plus celle du clic.
  connect() {
    this.titleTarget.style.viewTransitionName = ""
  }

  mark() {
    this.titleTarget.style.viewTransitionName = "session-title"
  }
}
