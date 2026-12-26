// Fait défiler un nombre de 0 à sa valeur quand il apparaît à l'écran.
// Un contenu non numérique (« Or ») est laissé tel quel.
import { Controller } from "@hotwired/stimulus"
import { gsap, reducedMotion } from "motion/gsap"

export default class extends Controller {
  connect() {
    const target = parseInt(this.element.textContent.trim(), 10)
    if (Number.isNaN(target) || reducedMotion()) return

    const counter = { value: 0 }
    this.element.textContent = "0"
    this.tween = gsap.to(counter, {
      value: target, duration: 2, ease: "power3.out",
      scrollTrigger: { trigger: this.element, start: "top bottom", once: true },
      onUpdate: () => { this.element.textContent = Math.round(counter.value) }
    })
  }

  disconnect() {
    this.tween?.scrollTrigger?.kill()
    this.tween?.kill()
  }
}
