import { Controller } from "@hotwired/stimulus"

// Client-side filtering of the expense and budget lists (no request to the server).
//   Each dropdown:  <div class="dropdown" data-filter-key="month">  with a <span data-label>
//   Each option:    <a class="dropdown-item" data-value="3" data-action="list-filter#select">
//   Each list item: <div data-list-filter-target="item" data-month="3">
// An item is shown when it matches every chosen filter ("" means "all").
// Uses Tailwind's "hidden" class: tailwind.config.js sets important: true, so utility classes
// like "flex" beat inline styles and the hidden attribute, but "hidden" comes later and wins.
export default class extends Controller {
  static targets = ["item", "message"]

  connect() {
    this.filters = {}
    this.apply()
  }

  select(event) {
    event.preventDefault()
    const option = event.currentTarget
    const dropdown = option.closest(".dropdown")
    this.filters[dropdown.dataset.filterKey] = option.dataset.value

    dropdown.querySelector("[data-label]").textContent = option.textContent.trim()
    dropdown.querySelectorAll(".dropdown-item").forEach((o) => o.classList.toggle("is-active", o === option))
    dropdown.classList.remove("is-active")

    this.apply()
  }

  apply() {
    let visible = 0
    this.itemTargets.forEach((item) => {
      const match = Object.entries(this.filters).every(([key, value]) => !value || item.dataset[key] === value)
      item.classList.toggle("hidden", !match)
      if (match) visible++
    })
    if (this.hasMessageTarget) this.messageTarget.classList.toggle("hidden", visible > 0)
  }
}
