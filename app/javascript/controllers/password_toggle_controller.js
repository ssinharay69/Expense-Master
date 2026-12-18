import { Controller } from "@hotwired/stimulus"

// Shows/hides a password field. Used by shared/_password_field.
export default class extends Controller {
  static targets = ["input", "icon"]

  toggle() {
    const input = this.inputTarget
    input.type = input.type === "password" ? "text" : "password"
    this.iconTarget.classList.toggle("fa-eye")
    this.iconTarget.classList.toggle("fa-eye-slash")
    input.focus()
    input.setSelectionRange(input.value.length, input.value.length)
  }
}
