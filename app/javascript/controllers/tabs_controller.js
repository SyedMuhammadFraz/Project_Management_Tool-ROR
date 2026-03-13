import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "content"]

  connect() {
    if (!this.hasActiveTab()) {
      this.activate(this.buttonTargets[0])
    }
  }

  switch(event) {
    const button = event.currentTarget
    this.activate(button)
  }

  activate(button) {
    const targetId = button.dataset.tabTarget

    this.buttonTargets.forEach(btn => {
      btn.classList.remove("border-purple-600", "text-purple-600")
      btn.classList.add("border-transparent", "hover:border-gray-300", "hover:text-gray-700")
    })

    this.contentTargets.forEach(content => {
      content.classList.add("hidden")
      content.classList.remove("block")
    })

    button.classList.add("border-purple-600", "text-purple-600")
    button.classList.remove("border-transparent", "hover:border-gray-300", "hover:text-gray-700")

    const activeContent = this.contentTargets.find(c => c.id === targetId)
    if (activeContent) {
      activeContent.classList.remove("hidden")
      activeContent.classList.add("block")
    }
  }

  hasActiveTab() {
    return this.buttonTargets.some(btn => btn.classList.contains("border-purple-600"))
  }
}
