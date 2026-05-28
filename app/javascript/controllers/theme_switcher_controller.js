import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="theme-switcher"
// Manages theme switching with development mode support
export default class extends Controller {
  static targets = ["checkbox"]
  static values = {
    environment: String  // 'development' or 'production'
  }

  connect() {
    console.log("✅ Theme switcher controller connected!")
    console.log(`📍 Environment: ${this.environmentValue || 'production'}`)
    this.loadTheme()
  }

  toggle() {
    const currentTheme = document.documentElement.getAttribute('data-theme')
    const isDark = this.isDarkTheme(currentTheme)
    const newTheme = isDark ? this.getLightTheme() : this.getDarkTheme()
    this.setTheme(newTheme)
  }

  setTheme(theme) {
    document.documentElement.setAttribute('data-theme', theme)
    localStorage.setItem('theme-preference', this.isDarkTheme(theme) ? 'dark' : 'light')

    // Toggle dark class for logo switching
    if (this.isDarkTheme(theme)) {
      document.documentElement.classList.add('dark')
    } else {
      document.documentElement.classList.remove('dark')
    }

    // Update checkbox state
    if (this.hasCheckboxTarget) {
      this.checkboxTarget.checked = this.isDarkTheme(theme)
    }
  }

  loadTheme() {
    const theme = this.getTheme()
    document.documentElement.setAttribute('data-theme', theme)

    // Toggle dark class for logo switching
    if (this.isDarkTheme(theme)) {
      document.documentElement.classList.add('dark')
    } else {
      document.documentElement.classList.remove('dark')
    }

    // Update checkbox state
    if (this.hasCheckboxTarget) {
      this.checkboxTarget.checked = this.isDarkTheme(theme)
    }
  }

  getTheme() {
    const preference = localStorage.getItem('theme-preference') || 'dark'

    // In development, use development-specific themes
    if (this.isDevelopment()) {
      return preference === 'dark' ? 'development-dark' : 'development'
    }

    // In production, use standard themes
    return preference === 'dark' ? 'dark' : 'light'
  }

  getLightTheme() {
    return this.isDevelopment() ? 'development' : 'light'
  }

  getDarkTheme() {
    return this.isDevelopment() ? 'development-dark' : 'dark'
  }

  isDarkTheme(theme) {
    return theme === 'dark' || theme === 'development-dark'
  }

  isDevelopment() {
    return this.environmentValue === 'development'
  }
}
