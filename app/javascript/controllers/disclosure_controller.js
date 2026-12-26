import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  outside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  close(event) {
    this.element.open = false
    if (event?.key === "Escape") this.element.querySelector("summary").focus()
  }
}
