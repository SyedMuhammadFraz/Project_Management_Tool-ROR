import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    const index = Array.from(document.querySelectorAll(".flash-message")).indexOf(this.element)
    this.element.style.top = `${1.5 + index * 4}rem`

    setTimeout(() => {
      this.element.classList.add("opacity-0", "-translate-y-2")
      setTimeout(() => this.element.remove(), 700)
    }, 2000)
  }
}
