// L'élément est attiré par le curseur quand il passe à proximité.
import { Controller } from "@hotwired/stimulus"
import { gsap, reducedMotion, finePointer } from "motion/gsap"

export default class extends Controller {
  static values = { strength: { type: Number, default: 0.35 } }

  connect() {
    if (reducedMotion() || !finePointer()) return

    this.xTo = gsap.quickTo(this.element, "x", { duration: 0.6, ease: "elastic.out(1, 0.4)" })
    this.yTo = gsap.quickTo(this.element, "y", { duration: 0.6, ease: "elastic.out(1, 0.4)" })
    this.move = this.move.bind(this)
    this.leave = this.leave.bind(this)
    this.element.addEventListener("pointermove", this.move)
    this.element.addEventListener("pointerleave", this.leave)
  }

  disconnect() {
    this.element.removeEventListener("pointermove", this.move)
    this.element.removeEventListener("pointerleave", this.leave)
    gsap.set(this.element, { clearProps: "transform" })
  }

  move(event) {
    const { left, top, width, height } = this.element.getBoundingClientRect()
    this.xTo((event.clientX - left - width / 2) * this.strengthValue)
    this.yTo((event.clientY - top - height / 2) * this.strengthValue)
  }

  leave() {
    this.xTo(0)
    this.yTo(0)
  }
}
