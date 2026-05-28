import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="beta-modal"
export default class extends Controller {
  static targets = ["modal", "emailInput"]
  static values = { userEmail: String }

  connect() {
    console.log("✅ BetaModal controller connected!")
    console.log("📧 User email value:", this.userEmailValue)
    console.log("🎯 Modal target:", this.hasModalTarget ? "Found" : "NOT FOUND")

    // Pre-fill email if user is authenticated
    if (this.hasUserEmailValue && this.userEmailValue) {
      console.log("📝 Pre-filling email input with:", this.userEmailValue)
      if (this.hasEmailInputTarget) {
        this.emailInputTarget.value = this.userEmailValue
      }
    }
  }

  open(event) {
    console.log("🚀 Open method called!", event)
    event.preventDefault()

    if (!this.hasModalTarget) {
      console.error("❌ Modal target not found!")
      return
    }

    // Track modal open event
    this.trackEvent("beta_modal_opened")

    console.log("📂 Opening modal...")
    this.modalTarget.showModal()
    console.log("✅ Modal opened!")
  }

  // Track event via API
  trackEvent(eventName, metadata = {}) {
    fetch("/events", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json"
      },
      body: JSON.stringify({
        event_name: eventName,
        metadata: metadata
      })
    }).catch(error => {
      console.error("Failed to track event:", error)
    })
  }

  close() {
    console.log("🔒 Close method called!")
    if (this.hasModalTarget) {
      this.modalTarget.close()
      console.log("✅ Modal closed!")
    }
  }

  closeOnBackdropClick(event) {
    console.log("🖱️ Backdrop click detected")
    // Close if clicking on the backdrop (not the modal content)
    if (event.target === this.modalTarget) {
      console.log("✅ Clicking backdrop, closing modal")
      this.close()
    }
  }

  closeOnEscape(event) {
    if (event.key === "Escape") {
      console.log("⌨️ Escape key pressed, closing modal")
      this.close()
    }
  }
}
