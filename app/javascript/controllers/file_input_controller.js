import { Controller } from "@hotwired/stimulus"

// Bulma file input: shows the chosen file name and a button to clear it.
export default class extends Controller {
  static targets = ["input", "name", "clear"]

  connect() {
    this.update()
  }

  update() {
    const file = this.inputTarget.files[0]
    this.nameTarget.textContent = file ? file.name : "No file chosen"
    this.clearTarget.classList.toggle("hidden", !file)
  }

  clear(event) {
    event.preventDefault()
    this.inputTarget.value = ""
    this.update()
  }
}
