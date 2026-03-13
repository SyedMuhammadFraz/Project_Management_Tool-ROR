import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "icon"]

  connect() {}

  toggle() {
    if (this.isExpanded) {
      this.expand()
    } else {
      this.collapse()
    }
  }

  expand() {
    this.contentTarget.style.maxHeight = this.contentTarget.scrollHeight + "px"
    this.iconTarget.style.transform = "rotate(0deg)"
    this.isExpanded = false
  }

  collapse() {
    this.contentTarget.style.maxHeight = "0"
    this.iconTarget.style.transform = "rotate(-90deg)"
    this.isExpanded = true
  }
}
