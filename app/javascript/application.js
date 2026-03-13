// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"

window.Turbo = Turbo

console.log("Turbo loaded:", Turbo)

document.addEventListener("turbo:load", () => {
  console.log("Turbo:load event fired!")
})

document.addEventListener("turbo:frame-load", () => {
  console.log("Turbo frame loaded!")
})
