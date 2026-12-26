// Séquence d'entrée du hero : chaque cible `item` arrive l'une après l'autre.
import { Controller } from "@hotwired/stimulus"
import { gsap, reducedMotion } from "motion/gsap"

export default class extends Controller {
  static targets = ["item"]

  connect() {
    if (reducedMotion()) return

    this.ctx = gsap.context(() => {
      gsap.from(this.itemTargets, {
        autoAlpha: 0, y: 32, filter: "blur(8px)", duration: 1.2, stagger: 0.12, delay: 0.5,
        clearProps: "filter,transform"
      })
    }, this.element)
  }

  disconnect() {
    this.ctx?.revert()
  }
}
