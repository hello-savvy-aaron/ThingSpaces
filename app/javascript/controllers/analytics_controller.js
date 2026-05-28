import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="analytics"
export default class extends Controller {
  connect() {
    // Track page view when the controller connects
    this.trackPageView()
  }

  trackPageView() {
    // Don't track page views on admin pages
    if (window.location.pathname.startsWith('/admin')) {
      return
    }

    const csrfToken = document.querySelector('[name="csrf-token"]')?.content

    if (!csrfToken) {
      console.warn("CSRF token not found, skipping page view tracking")
      return
    }

    fetch("/events", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
        "X-CSRF-Token": csrfToken
      },
      body: JSON.stringify({
        event_name: "page_view",
        metadata: {
          url: window.location.href,
          path: window.location.pathname,
          referrer: document.referrer || null,
          screen: `${window.screen.width}x${window.screen.height}`,
          viewport: `${window.innerWidth}x${window.innerHeight}`
        }
      })
    }).catch(error => {
      console.error("Failed to track page view:", error)
    })
  }
}
