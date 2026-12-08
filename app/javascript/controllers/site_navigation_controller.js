import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  connect() {
    this.collapse()
    this.element.classList.add("site-header--collapsible")
  }

  disconnect() {
    this.element.classList.remove("site-header--collapsible")
  }

  toggleMenu() {
    this.toggleTarget.setAttribute("aria-expanded", String(!this.expanded))
  }

  collapse() {
    this.toggleTarget.setAttribute("aria-expanded", "false")
  }

  dismiss() {
    if (!this.expanded || this.toggleTarget.getClientRects().length === 0) return

    this.collapse()
    this.toggleTarget.focus()
  }

  get expanded() {
    return this.toggleTarget.getAttribute("aria-expanded") === "true"
  }
}
