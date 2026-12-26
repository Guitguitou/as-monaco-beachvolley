import { Controller } from "@hotwired/stimulus"

// Soumet le formulaire de filtres d'un tableau à chaque changement ; la
// saisie libre attend une courte pause pour ne pas lancer une requête par touche.
// Les champs de filtre vivent dans l'en-tête du tableau, hors du formulaire
// (attribut `form`), pour que les lignes puissent porter leurs propres boutons.
export default class extends Controller {
  static targets = ["form"]
  static values = { delay: { type: Number, default: 300 } }

  // Le tableau est remplacé à chaque réponse. On retient le champ en cours pour
  // rendre le focus, le curseur et les touches tapées pendant le chargement.
  connect() {
    this.element.addEventListener("turbo:before-frame-render", this.remember)
    this.element.addEventListener("turbo:frame-render", this.restore)
  }

  remember = () => {
    const field = document.activeElement
    this.focused = null
    if (!this.element.contains(field) || !field.name) return

    const caret = ["text", "search"].includes(field.type) ? field.selectionStart : null
    this.focused = { name: field.name, value: field.value, checkbox: field.type === "checkbox", caret }
  }

  restore = () => {
    if (!this.focused) return
    const { name, value, checkbox, caret } = this.focused
    const field = [...this.element.querySelectorAll("input, select")]
      .find((candidate) => candidate.name === name && (!checkbox || candidate.value === value))
    if (!field) return

    const details = field.closest("details")
    if (details) details.open = true
    field.focus({ preventScroll: true })
    if (caret === null) return

    const pending = field.value !== value
    field.value = value
    field.setSelectionRange(caret, caret)
    if (pending) this.debouncedSubmit()
  }

  formTargetConnected(form) {
    // Les champs vides n'encombrent pas l'URL partageable.
    form.addEventListener("formdata", (event) => {
      for (const [key, value] of [...event.formData.entries()]) {
        if (value === "") event.formData.delete(key)
      }
    })
  }

  submit() {
    clearTimeout(this.timeout)
    this.formTarget.requestSubmit()
  }

  debouncedSubmit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.formTarget.requestSubmit(), this.delayValue)
  }

  disconnect() {
    this.element.removeEventListener("turbo:before-frame-render", this.remember)
    this.element.removeEventListener("turbo:frame-render", this.restore)
    clearTimeout(this.timeout)
  }
}
