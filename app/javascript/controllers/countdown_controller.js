import { Controller } from "@hotwired/stimulus"

// Compte à rebours vivant : « dans 2h14 », puis « en cours » au coup d'envoi.
// Le serveur affiche déjà la bonne valeur ; ceci ne fait que la tenir à jour.
export default class extends Controller {
  static values = { start: String }

  connect() {
    this.tick()
    this.timer = setInterval(() => this.tick(), 20000)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  tick() {
    const minutes = Math.ceil((new Date(this.startValue) - Date.now()) / 60000)
    this.element.textContent = this.label(minutes)
  }

  label(minutes) {
    if (minutes <= 0) return "en cours"
    if (minutes < 60) return `dans ${minutes} min`

    const rest = minutes % 60
    return `dans ${Math.floor(minutes / 60)}h${rest ? `${String(rest).padStart(2, "0")}` : ""}`
  }
}
