import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu"]

  connect() {
    this.close()
  }

  toggle() {
    if (this.menuTarget.classList.contains("hidden")) {
      this.open()
    } else {
      this.close()
    }
  }

  open() {
    this.menuTarget.classList.remove("hidden")
    this.menuTarget.classList.add("animate-fade-in")
  }

  close() {
    this.menuTarget.classList.add("hidden")
    this.menuTarget.classList.remove("animate-fade-in")
  }

  copyLink() {
    const url = this.element.dataset.shareUrl
    navigator.clipboard.writeText(url)
    this.showToast("Link copied!")
    this.close()
  }

  shareText() {
    const url = this.element.dataset.shareUrl
    const text = `Check out this QR code: ${url}`
    
    if (navigator.share) {
      navigator.share({
        title: 'ThingSpaces QR Code',
        text: text,
        url: url
      }).catch(() => {})
    } else {
      navigator.clipboard.writeText(text)
      this.showToast("Text copied!")
    }
    this.close()
  }

  shareEmail() {
    const url = this.element.dataset.shareUrl
    const subject = encodeURIComponent("Check out this QR code")
    const body = encodeURIComponent(`I created a QR code with ThingSpaces:\n\n${url}`)
    window.location.href = `mailto:?subject=${subject}&body=${body}`
    this.close()
  }

  showToast(message) {
    const toast = document.createElement('div')
    toast.className = 'toast toast-top toast-center z-50'
    toast.innerHTML = `<div class="alert alert-success"><span>${message}</span></div>`
    document.body.appendChild(toast)
    setTimeout(() => toast.remove(), 2000)
  }
}
