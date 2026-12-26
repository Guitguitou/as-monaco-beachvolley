import { Controller } from "@hotwired/stimulus"

// Ouvre un <dialog> natif en modale. Un clic sur le fond la ferme.
export default class extends Controller {
  static targets = ["dialog", "trigger"]

  open() {
    this.dialogTarget.showModal()
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    this.dialogTarget.close()
  }

  reset() {
    if (this.hasTriggerTarget) this.triggerTarget.setAttribute("aria-expanded", "false")
  }

  backdropClose(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
