import { Controller } from "@hotwired/stimulus"

// Mobile "burger" menu toggle (Bulma uses the is-active class).
export default class extends Controller {
  static targets = ["burger", "menu"]

  toggle() {
    this.burgerTarget.classList.toggle("is-active")
    this.menuTarget.classList.toggle("is-active")
  }
}
