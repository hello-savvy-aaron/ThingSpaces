import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="countdown"
export default class extends Controller {
  static targets = ["days", "hours", "minutes", "seconds"]
  static values = { date: String }

  connect() {
    // Set the launch date - Thanksgiving Day 2025 (November 27th) at midnight
    this.launchDate = new Date('2025-11-27T00:00:00')

    // Update immediately and then every second
    this.updateCountdown()
    this.interval = setInterval(() => this.updateCountdown(), 1000)
  }

  disconnect() {
    if (this.interval) {
      clearInterval(this.interval)
    }
  }

  updateCountdown() {
    const now = new Date().getTime()
    const distance = this.launchDate - now

    if (distance < 0) {
      // Launch date has passed
      this.daysTarget.style.setProperty('--value', 0)
      this.hoursTarget.style.setProperty('--value', 0)
      this.minutesTarget.style.setProperty('--value', 0)
      this.secondsTarget.style.setProperty('--value', 0)
      if (this.interval) {
        clearInterval(this.interval)
      }
      return
    }

    const days = Math.floor(distance / (1000 * 60 * 60 * 24))
    const hours = Math.floor((distance % (1000 * 60 * 60 * 24)) / (1000 * 60 * 60))
    const minutes = Math.floor((distance % (1000 * 60 * 60)) / (1000 * 60))
    const seconds = Math.floor((distance % (1000 * 60)) / 1000)

    this.daysTarget.style.setProperty('--value', days)
    this.hoursTarget.style.setProperty('--value', hours)
    this.minutesTarget.style.setProperty('--value', minutes)
    this.secondsTarget.style.setProperty('--value', seconds)
  }
}
