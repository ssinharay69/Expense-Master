import { Controller } from "@hotwired/stimulus"

// Closes a Bulma modal by removing it from the page.
export default class extends Controller {
  close() {
    this.element.remove()
  }
}
