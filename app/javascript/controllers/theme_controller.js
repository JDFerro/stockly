import { Controller } from "@hotwired/stimulus"

// Light / dark theme. Follows the OS by default; an explicit choice is remembered in localStorage.
export default class extends Controller {
  static targets = ["label"]

  connect() {
    let saved = null
    try { saved = localStorage.getItem("theme") } catch (_) {}
    if (saved) this.element.dataset.theme = saved
    this.render()
  }

  toggle() {
    const next = this.current() === "dark" ? "light" : "dark"
    this.element.dataset.theme = next
    try { localStorage.setItem("theme", next) } catch (_) {}
    this.render()
  }

  current() {
    return this.element.dataset.theme ||
      (window.matchMedia("(prefers-color-scheme: dark)").matches ? "dark" : "light")
  }

  render() {
    if (this.hasLabelTarget) this.labelTarget.textContent = this.current() === "dark" ? "☀ Light mode" : "☾ Dark mode"
  }
}
