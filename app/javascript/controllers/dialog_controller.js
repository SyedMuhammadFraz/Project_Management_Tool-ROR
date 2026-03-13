import { Controller } from "@hotwired/stimulus"

export default class extends Controller {

  static targets = ["modal", "frame"]

  open() {
    this.modalTarget.showModal()
  }

  submitEnd(e) {
    if (e.detail.success) {
      this.close()
    }
  }

  close() {
    this.modalTarget.close()
    this.frameTarget.removeAttribute("src")
    this.frameTarget.innerHTML = ""
  }

  clickOutside(event) {
    if (event.target === this.modalTarget) {
      this.close()
    }
  }
}
