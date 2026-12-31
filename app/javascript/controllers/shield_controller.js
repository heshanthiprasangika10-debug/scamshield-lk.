import { Controller } from "@hotwired/stimulus"

const HISTORY_KEY = "scamshield-history"
const THEME_KEY = "scamshield-theme"

export default class extends Controller {
  static targets = ["form", "input", "count", "submit", "status", "result", "number", "historyCard", "history"]

  connect() {
    const theme = this.read(THEME_KEY)
    if (theme) document.documentElement.dataset.theme = theme

    this.count()
    if (this.hasResultTarget) {
      this.saveResult()
      this.animateScore()
      this.resultTarget.scrollIntoView({ behavior: "smooth", block: "start" })
    }
    this.showHistory()

    this.restore = () => {
      this.submitTarget.disabled = false
      this.submitTarget.value = "Check message"
    }
    window.addEventListener("pageshow", this.restore)
  }

  disconnect() {
    window.removeEventListener("pageshow", this.restore)
    cancelAnimationFrame(this.frame)
  }

  count() {
    this.countTarget.textContent = `${this.inputTarget.value.length} / 5000`
  }

  shortcut(event) {
    if (event.key === "Enter" && (event.ctrlKey || event.metaKey)) {
      event.preventDefault()
      this.formTarget.requestSubmit()
    }
  }

  loading() {
    this.submitTarget.value = "Checking…"
    setTimeout(() => { this.submitTarget.disabled = true })
  }

  async paste() {
    try {
      const text = await navigator.clipboard.readText()
      this.inputTarget.value = text.slice(0, 5000)
      this.count()
    } catch {
      this.say("Could not read the clipboard. Press Ctrl + V instead.")
      this.inputTarget.focus()
    }
  }

  clear() {
    this.inputTarget.value = ""
    this.count()
    this.inputTarget.focus()
  }

  toggleTheme() {
    const theme = document.documentElement.dataset.theme === "light" ? "dark" : "light"
    document.documentElement.dataset.theme = theme
    this.write(THEME_KEY, theme)
  }

  async copyReport() {
    const { score, level } = this.resultTarget.dataset
    const signs = [...this.resultTarget.querySelectorAll(".findings strong")].map((el) => `- ${el.textContent}`)
    const report = [`ScamShield LK: ${level} risk (${score}/100)`, ...signs].join("\n")

    try {
      await navigator.clipboard.writeText(report)
      this.say("Report copied.")
    } catch {
      this.say("Could not copy the report.")
    }
  }

  animateScore() {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return

    const target = Number(this.resultTarget.dataset.score)
    const start = performance.now()
    const step = (now) => {
      const progress = Math.min(Math.max((now - start) / 1000, 0), 1)
      this.numberTarget.textContent = Math.round(target * progress)
      if (progress < 1) this.frame = requestAnimationFrame(step)
    }
    this.frame = requestAnimationFrame(step)
  }

  saveResult() {
    const { score, level } = this.resultTarget.dataset
    const items = [{ score, level, time: new Date().toLocaleString() }, ...this.items()]
    this.write(HISTORY_KEY, JSON.stringify(items.slice(0, 5)))
  }

  showHistory() {
    const items = this.items()
    this.historyCardTarget.hidden = items.length === 0
    this.historyTarget.replaceChildren(...items.map((item) => {
      const row = document.createElement("li")
      row.className = item.level
      row.textContent = `${item.level.toUpperCase()} · ${item.score}/100 · ${item.time}`
      return row
    }))
  }

  clearHistory() {
    this.write(HISTORY_KEY, "[]")
    this.showHistory()
  }

  items() {
    try {
      return JSON.parse(this.read(HISTORY_KEY)) || []
    } catch {
      return []
    }
  }

  read(key) {
    try {
      return localStorage.getItem(key)
    } catch {
      return null
    }
  }

  write(key, value) {
    try {
      localStorage.setItem(key, value)
    } catch {
      // Storage can be blocked. The checker still works.
    }
  }

  say(text) {
    this.statusTarget.textContent = text
  }
}
