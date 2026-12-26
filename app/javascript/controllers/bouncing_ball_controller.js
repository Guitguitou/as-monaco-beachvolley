// Ballon qui rebondit sur le sable : écrasement à l'impact, ombre qui suit,
// rotation continue. Cibles : `ball` et `shadow`.
import { Controller } from "@hotwired/stimulus"
import { gsap, reducedMotion } from "motion/gsap"

export default class extends Controller {
  static targets = ["ball", "shadow"]

  connect() {
    if (reducedMotion()) return

    this.ctx = gsap.context(() => {
      gsap.from(this.element, { autoAlpha: 0, y: -240, duration: 1.4, ease: "bounce.out", delay: 0.8 })

      const bounce = gsap.timeline({ repeat: -1, delay: 2.2 })
      bounce
        .to(this.ballTarget, { y: -180, duration: 0.55, ease: "power2.out" })
        .to(this.shadowTarget, { scale: 0.45, autoAlpha: 0.25, duration: 0.55, ease: "power2.out" }, "<")
        .to(this.ballTarget, { y: 0, duration: 0.5, ease: "power2.in" })
        .to(this.shadowTarget, { scale: 1, autoAlpha: 0.6, duration: 0.5, ease: "power2.in" }, "<")
        .to(this.ballTarget, { scaleY: 0.82, scaleX: 1.12, duration: 0.08, transformOrigin: "50% 100%", yoyo: true, repeat: 1 })

      gsap.to(this.ballTarget.querySelector("svg"), { rotate: 360, duration: 3, repeat: -1, ease: "none" })
    }, this.element)
  }

  disconnect() {
    this.ctx?.revert()
  }
}
