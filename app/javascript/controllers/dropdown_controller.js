import { Controller } from "@hotwired/stimulus"

// Bulma click dropdown: opens on click, closes when clicking anywhere else.
export default class extends Controller {
  toggle() {
    this.element.classList.toggle("is-active")
  }

  hide(event) {
    if (!this.element.contains(event.target)) this.element.classList.remove("is-active")
  }
}
