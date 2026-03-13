import { Controller } from "@hotwired/stimulus"
import Chart from "chart.js/auto"

export default class extends Controller {
  static values = { data: Object, type: String }

  connect() {
    new Chart(this.element, {
      type: this.typeValue || "bar",
      data: this.dataValue,
      options: {
        responsive: true,
        plugins: {
          legend: { position: "bottom" },
          title: { display: true, text: "Project Data" }
        }
      }
    })
  }
}
