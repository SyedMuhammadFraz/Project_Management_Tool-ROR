import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["list"]

  connect() {
    this.element.addEventListener("dragover", this.allowDrop.bind(this))
    this.element.addEventListener("drop", this.drop.bind(this))
  }

  start(event) {
    event.dataTransfer.setData("text/plain", event.target.dataset.id)
  }

  allowDrop(event) {
    event.preventDefault()
  }

  drop(event) {
    event.preventDefault()

    const taskId = event.dataTransfer.getData("text/plain")
    const newStatus = this.element.dataset.status

    const task = document.querySelector(`[data-id='${taskId}']`)

    const projectId = task.dataset.projectId
    const organizationId = task.dataset.organizationId

    const oldList = task.closest(".task-list")

    const newList = this.element.querySelector(".task-list")

    if (newList) {
      const emptyMessage = newList.querySelector(".no-tasks-message")
      if (emptyMessage) emptyMessage.remove()
      newList.appendChild(task)
    }

    if (oldList && oldList.children.length === 0) {
      const noTaskMessage = document.createElement("p")
      noTaskMessage.className =
        "text-sm text-gray-400 italic text-center py-4 no-tasks-message"
      noTaskMessage.textContent = "No tasks"
      oldList.appendChild(noTaskMessage)
    }

    this.updateTaskCounts(oldList, newList)

    fetch(`/organizations/${organizationId}/projects/${projectId}/tasks/${taskId}/move`, {
      method: "PATCH",
      headers: {
        "Content-Type": "application/json",
        "Accept": "text/vnd.turbo-stream.html",
        "X-CSRF-Token": document.querySelector("[name='csrf-token']").content
      },
      body: JSON.stringify({ status: newStatus })
    })
  }

  updateTaskCounts(oldList, newList) {
    const getStatus = list => list.closest("[data-status]")?.dataset.status
    const oldStatus = getStatus(oldList)
    const newStatus = getStatus(newList)

    if (oldStatus) {
      const oldCountEl = document.querySelector(`#count-${oldStatus}`)
      if (oldCountEl)
        oldCountEl.textContent = oldList.querySelectorAll(".task-card").length
    }

    if (newStatus) {
      const newCountEl = document.querySelector(`#count-${newStatus}`)
      if (newCountEl)
        newCountEl.textContent = newList.querySelectorAll(".task-card").length
    }
  }
}
