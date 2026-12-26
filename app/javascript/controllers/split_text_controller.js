// Révèle un titre ligne par ligne, chaque lettre surgissant d'un masque.
//   <h1 data-controller="split-text" data-split-text-delay-value="0.2">
import { Controller } from "@hotwired/stimulus"
import { gsap, SplitText, reducedMotion } from "motion/gsap"

export default class extends Controller {
  static values = { delay: { type: Number, default: 0 } }

  connect() {
    if (reducedMotion()) return

    this.ctx = gsap.context(() => {
      SplitText.create(this.element, {
        type: "lines,chars",
        mask: "lines",
        autoSplit: true,
        onSplit: (split) => gsap.from(split.chars, {
          yPercent: 110, rotate: 6, duration: 1.2, stagger: 0.03, delay: this.delayValue
        })
      })
    }, this.element)
  }

  disconnect() {
    this.ctx?.revert()
  }
}
