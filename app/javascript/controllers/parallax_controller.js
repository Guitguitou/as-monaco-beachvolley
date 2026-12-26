// Fond qui défile plus lentement que la page, avec un léger zoom d'entrée.
//   <div data-controller="parallax" data-parallax-speed-value="0.3">
import { Controller } from "@hotwired/stimulus"
import { gsap, reducedMotion } from "motion/gsap"

export default class extends Controller {
  static values = { speed: { type: Number, default: 0.3 } }

  connect() {
    if (reducedMotion()) return

    const section = this.element.parentElement
    this.ctx = gsap.context(() => {
      gsap.fromTo(this.element, { scale: 1.25 }, { scale: 1.1, duration: 2.4 })
      gsap.to(this.element, {
        yPercent: this.speedValue * 100, ease: "none",
        scrollTrigger: { trigger: section, start: "top top", end: "bottom top", scrub: true }
      })
    })
  }

  disconnect() {
    this.ctx?.revert()
  }
}
