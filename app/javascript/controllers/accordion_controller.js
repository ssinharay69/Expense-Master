import { Controller } from "@hotwired/stimulus"

// One category on the Category Management page. Opening it closes the others.
export default class extends Controller {
  static targets = ["content", "icon"]

  toggle() {
    this.contentTarget.classList.contains("hidden") ? this.open() : this.close()
  }

  open() {
    this.dispatch("opening") // other accordions listen and close themselves
    this.contentTarget.classList.remove("hidden")
    this.iconTarget.classList.replace("fa-chevron-down", "fa-chevron-up")
  }

  close() {
    this.contentTarget.classList.add("hidden")
    this.iconTarget.classList.replace("fa-chevron-up", "fa-chevron-down")
  }

  closeOthers(event) {
    if (event.target !== this.element) this.close()
  }
}
