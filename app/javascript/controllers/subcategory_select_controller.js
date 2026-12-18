import { Controller } from "@hotwired/stimulus"

// Fills the sub-category <select> with the chosen category's sub-categories.
export default class extends Controller {
  static targets = ["category", "subcategory"]
  // After a failed submit the form is re-rendered; this keeps the previous choice.
  static values = { selected: String }

  connect() {
    if (this.categoryTarget.value) this.load()
    else this.subcategoryTarget.disabled = true
  }

  async load() {
    const select = this.subcategoryTarget
    const keep = select.value || this.selectedValue
    this.selectedValue = ""
    select.disabled = true
    select.replaceChildren(new Option("Select Sub-category", ""))
    const categoryId = this.categoryTarget.value
    if (!categoryId) return

    const response = await fetch(`/admin/categories/${categoryId}/subcategories`, {
      headers: { Accept: "application/json" },
    })
    if (!response.ok) return

    const subcategories = await response.json()
    subcategories.forEach((s) => select.add(new Option(s.name, s.id, false, String(s.id) === keep)))
    select.disabled = false
  }
}
