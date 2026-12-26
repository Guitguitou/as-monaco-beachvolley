// Posé sur <body> : fait entrer en cascade les éléments `.motion-reveal`
// (cartes) et `[data-reveal]` quand ils arrivent à l'écran.
import { Controller } from "@hotwired/stimulus"
import { gsap, ScrollTrigger, reducedMotion } from "motion/gsap"

const SELECTOR = ".motion-reveal, [data-reveal]"

export default class extends Controller {
  connect() {
    if (reducedMotion()) return

    this.ctx = gsap.context(() => {
      // `opacity` et non `autoAlpha` : un lien pas encore révélé reste atteignable au clavier.
      gsap.set(SELECTOR, { opacity: 0, y: 48, scale: 0.98 })
      ScrollTrigger.batch(SELECTOR, {
        start: "top 92%",
        once: true,
        onEnter: (batch) => gsap.to(batch, {
          opacity: 1, y: 0, scale: 1, duration: 1.1, stagger: 0.08, overwrite: true,
          clearProps: "transform"
        })
      })
    }, this.element)
  }

  disconnect() {
    this.ctx?.revert()
  }
}
