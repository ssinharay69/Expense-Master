import { Controller } from "@hotwired/stimulus"

// Tabs: each tab has data-tabs-panel-param="<panel id>".
export default class extends Controller {
  static targets = ["tab", "panel"]
  static classes = ["active"]

  select(event) {
    event.preventDefault()
    const panelId = event.params.panel
    this.tabTargets.forEach((tab) => {
      this.activeClasses.forEach((c) => tab.classList.toggle(c, tab === event.currentTarget))
    })
    this.panelTargets.forEach((panel) => panel.classList.toggle("hidden", panel.id !== panelId))
  }
}
