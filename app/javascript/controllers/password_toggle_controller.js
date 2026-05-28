import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="password-toggle"
export default class extends Controller {
  static targets = ["input", "checkbox"]

  toggle(event) {
    event.preventDefault()

    const input = this.inputTarget
    const checkbox = this.checkboxTarget

    if (input.type === "password") {
      input.type = "text"
      checkbox.checked = true
    } else {
      input.type = "password"
      checkbox.checked = false
    }
  }
}
