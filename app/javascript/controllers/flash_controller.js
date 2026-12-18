import { Controller } from "@hotwired/stimulus"

// One flash message: closes on click, or by itself after a few seconds.
export default class extends Controller {
  static values = { timeout: { type: Number, default: 8000 } }

  connect() {
    this.timer = setTimeout(() => this.close(), this.timeoutValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  close() {
    this.element.remove()
  }
}
