import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dueDate", "reason"]

  connect() {
    this.originalDueDate = this.dueDateTarget?.value || ""
    this.reasonInput = this.reasonTarget.querySelector("input, textarea")
    if (this.reasonInput?.value?.trim()) {
      this.showReason()
    } else {
      this.hideReason()
    }
  }

  handleChange() {
    const currentDueDate = this.dueDateTarget?.value || ""
    if (currentDueDate && currentDueDate !== this.originalDueDate) {
      this.showReason()
    } else {
      this.hideReason()
    }
  }

  showReason() {
    this.reasonTarget.classList.remove("hidden")
  }

  hideReason() {
    this.reasonTarget.classList.add("hidden")
    const input = this.reasonTarget.querySelector("input, textarea")
    if (input) input.value = ""
  }
}
