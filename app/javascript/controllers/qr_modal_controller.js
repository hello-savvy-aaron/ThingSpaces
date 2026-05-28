import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="qr-modal"
export default class extends Controller {
  static targets = ["modal", "urlInput", "shortUrlInput", "friendlySlugInput", "copySuccess", "copySlugSuccess", "submitButton", "downloadButton", "qrResult", "nameField", "emailField", "nameCheckmark", "emailCheckmark", "shareFab"]

  connect() {
    console.log("✅ QR Modal controller connected!")
    console.log("📋 Available targets:", Object.keys(this.constructor.targets))
    console.log("🎯 Modal target exists:", this.hasModalTarget)
    console.log("🔍 Modal element:", this.hasModalTarget ? this.modalTarget : "NOT FOUND")
  }

  open(event) {
    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
    console.log("🚀 QR Modal open() method called")
    console.log("📍 Event:", event)
    console.log("📍 Event type:", event?.type)
    console.log("📍 Event target:", event?.target)
    console.log("🎯 hasModalTarget:", this.hasModalTarget)

    if (event) {
      event.preventDefault()
      console.log("✅ Event.preventDefault() called")
    }

    if (!this.hasModalTarget) {
      console.error("❌ Modal target not found!")
      console.error("🔍 Searching for modal in DOM...")
      const modal = document.getElementById("qr-modal")
      console.error("🔍 Found by ID:", modal)
      console.error("🔍 Available targets:", this.constructor.targets)
      return
    }

    console.log("✅ Modal target found:", this.modalTarget)

    // Clear previous user link result
    const resultArea = document.getElementById("qr-code-result")
    console.log("🧹 Result area:", resultArea)
    if (resultArea) {
      resultArea.innerHTML = ""
      console.log("✅ Cleared previous result")
    }

    // Hide URL displays
    console.log("🙈 Hiding short URL displays...")
    this.hideShortUrl()
    console.log("✅ Short URL displays hidden")

    // Reset input field to https://
    console.log("🎯 hasUrlInputTarget:", this.hasUrlInputTarget)
    if (this.hasUrlInputTarget) {
      this.urlInputTarget.value = "https://"
      console.log("✅ URL input reset to https://")
    } else {
      console.warn("⚠️ No URL input target found")
    }

    console.log("🚪 About to call showModal()...")
    try {
      this.modalTarget.showModal()
      console.log("✅ showModal() called successfully!")
      console.log("🔍 Modal open attribute:", this.modalTarget.open)
    } catch (error) {
      console.error("❌ Error calling showModal():", error)
      return
    }

    // Focus input field and position cursor after https://
    console.log("⏱️ Setting focus timeout...")
    setTimeout(() => {
      console.log("⌨️ Focus timeout triggered")
      if (this.hasUrlInputTarget) {
        this.urlInputTarget.focus()
        this.urlInputTarget.setSelectionRange(8, 8) // Position cursor after "https://"
        console.log("✅ Input focused and cursor positioned")
      } else {
        console.warn("⚠️ No URL input target for focus")
      }
    }, 100)

    console.log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
  }

  close() {
    console.log("🔒 Closing QR modal")
    if (this.hasModalTarget) {
      this.modalTarget.close()
      console.log("✅ QR Modal closed!")
    }
  }

  closeOnBackdropClick(event) {
    // Close if clicking on the backdrop (not the modal content)
    if (event.target === this.modalTarget) {
      console.log("🖱️ Backdrop clicked, closing modal")
      this.close()
    }
  }

  closeOnEscape(event) {
    if (event.key === "Escape") {
      console.log("⌨️ Escape pressed, closing modal")
      this.close()
    }
  }

  submitForm(event) {
    // Allow Enter key to submit the form
    if (event.key === "Enter") {
      console.log("⏎ Enter pressed, submitting form")
      event.target.form.requestSubmit()
    }
  }

  handleSubmit(event) {
    console.log("📝 Form submitted, event:", event)

    // After turbo stream completes, show the short URL and friendly slug
    setTimeout(() => {
      this.showShortUrl()
    }, 100)
  }

  downloadQR(event) {
    console.log("💾 Downloading user link")
    event.preventDefault()

    // Get SVG data from qrResult target
    let svg = null
    if (this.hasQrResultTarget) {
      svg = this.qrResultTarget.dataset.svg
      console.log("📊 QR Result target found, SVG length:", svg ? svg.length : 0)
    } else {
      console.error("❌ No qrResult target found")
    }

    // Fallback: try to get SVG from the result area
    if (!svg) {
      const resultArea = document.getElementById("qr-code-result")
      if (resultArea) {
        const svgElement = resultArea.querySelector("[data-svg]")
        if (svgElement) {
          svg = svgElement.dataset.svg
          console.log("📊 Found SVG via fallback, length:", svg ? svg.length : 0)
        }
      }
    }

    if (!svg) {
      console.error("❌ No SVG data found")
      alert("Unable to download user link. Please try generating it again.")
      return
    }

    try {
      // Create a blob from the SVG
      const blob = new Blob([svg], { type: "image/svg+xml" })
      const urlObject = URL.createObjectURL(blob)

      // Create download link
      const link = document.createElement("a")
      link.href = urlObject
      link.download = `qrcode-${Date.now()}.svg`
      document.body.appendChild(link)
      link.click()
      document.body.removeChild(link)

      // Clean up
      URL.revokeObjectURL(urlObject)
      console.log("✅ user link downloaded successfully!")
    } catch (error) {
      console.error("❌ Download failed:", error)
      alert("Failed to download user link. Please try again.")
    }
  }

  selectAfterProtocol(event) {
    // When field is focused, position cursor after https://
    const input = event.target
    if (input.value === "https://") {
      setTimeout(() => {
        input.setSelectionRange(8, 8)
      }, 0)
    }
  }

  selectShortUrl(event) {
    // Select all text in the short URL input
    const input = event.target
    input.select()
    console.log("📝 Short URL text selected")
  }

  copyShortUrl(event) {
    console.log("📋 Copying short URL to clipboard")
    event.preventDefault()

    if (!this.hasShortUrlInputTarget) {
      console.error("❌ No short URL input target found")
      return
    }

    const shortUrl = this.shortUrlInputTarget.value

    if (!shortUrl) {
      console.error("❌ No short URL to copy")
      return
    }

    // Copy to clipboard
    navigator.clipboard.writeText(shortUrl).then(() => {
      console.log("✅ Short URL copied:", shortUrl)

      // Show success message
      if (this.hasCopySuccessTarget) {
        this.copySuccessTarget.classList.remove("hidden")

        // Hide success message after 2 seconds
        setTimeout(() => {
          this.copySuccessTarget.classList.add("hidden")
        }, 2000)
      }
    }).catch(err => {
      console.error("❌ Failed to copy short URL:", err)
      alert("Failed to copy short URL. Please try again.")
    })
  }

  selectFriendlySlug(event) {
    // Select all text in the friendly URL input
    const input = event.target
    input.select()
    console.log("📝 Friendly URL text selected")
  }

  copyFriendlySlug(event) {
    console.log("📋 Copying friendly URL to clipboard")
    event.preventDefault()

    if (!this.hasFriendlySlugInputTarget) {
      console.error("❌ No friendly URL input target found")
      return
    }

    const friendlyUrl = this.friendlySlugInputTarget.value

    if (!friendlyUrl) {
      console.error("❌ No friendly URL to copy")
      return
    }

    // Copy to clipboard
    navigator.clipboard.writeText(friendlyUrl).then(() => {
      console.log("✅ Friendly URL copied:", friendlyUrl)

      // Show success message
      if (this.hasCopySlugSuccessTarget) {
        this.copySlugSuccessTarget.classList.remove("hidden")

        // Hide success message after 2 seconds
        setTimeout(() => {
          this.copySlugSuccessTarget.classList.add("hidden")
        }, 2000)
      }
    }).catch(err => {
      console.error("❌ Failed to copy friendly URL:", err)
      alert("Failed to copy friendly URL. Please try again.")
    })
  }

  showShortUrl() {
    console.log("🔍 Looking for short URL and friendly URL...")

    const resultArea = document.getElementById("qr-code-result")
    console.log("Result area:", resultArea)

    if (resultArea) {
      const resultDiv = resultArea.querySelector("[data-short-url]")
      console.log("Result div:", resultDiv)

      if (resultDiv) {
        const shortUrl = resultDiv.dataset.shortUrl
        const friendlyUrl = resultDiv.dataset.friendlyUrl
        console.log("Short URL found:", shortUrl)
        console.log("Friendly URL found:", friendlyUrl)

        // Show the short URL display
        const shortUrlDisplay = document.getElementById("short-url-display")
        if (shortUrlDisplay && this.hasShortUrlInputTarget) {
          this.shortUrlInputTarget.value = shortUrl
          shortUrlDisplay.classList.remove("hidden")
          console.log("✅ Short URL displayed:", shortUrl)
        }

        // Show the friendly URL display
        const friendlySlugDisplay = document.getElementById("friendly-slug-display")
        if (friendlySlugDisplay && this.hasFriendlySlugInputTarget && friendlyUrl) {
          this.friendlySlugInputTarget.value = friendlyUrl
          friendlySlugDisplay.classList.remove("hidden")
          console.log("✅ Friendly URL displayed:", friendlyUrl)
        }

        // Show the download button
        const downloadButton = document.getElementById("download-qr-button")
        if (downloadButton) {
          downloadButton.classList.remove("hidden")
          console.log("✅ Download button shown")
        }

        // Show the share FAB
        if (this.hasShareFabTarget) {
          this.shareFabTarget.classList.remove("hidden")
          console.log("✅ Share FAB shown")
        }
      }
    }
  }

  hideShortUrl() {
    const shortUrlDisplay = document.getElementById("short-url-display")
    if (shortUrlDisplay) {
      shortUrlDisplay.classList.add("hidden")
    }

    const friendlySlugDisplay = document.getElementById("friendly-slug-display")
    if (friendlySlugDisplay) {
      friendlySlugDisplay.classList.add("hidden")
    }

    // Hide download button
    const downloadButton = document.getElementById("download-qr-button")
    if (downloadButton) {
      downloadButton.classList.add("hidden")
    }

    // Hide share FAB
    if (this.hasShareFabTarget) {
      this.shareFabTarget.classList.add("hidden")
      // Uncheck the FAB checkbox when hiding
      const fabCheckbox = document.getElementById("fab-checkbox")
      if (fabCheckbox) {
        fabCheckbox.checked = false
      }
    }

    // Hide copy success messages
    if (this.hasCopySuccessTarget) {
      this.copySuccessTarget.classList.add("hidden")
    }

    if (this.hasCopySlugSuccessTarget) {
      this.copySlugSuccessTarget.classList.add("hidden")
    }
  }

  saveName(event) {
    // Prevent form submission on Enter key
    if (event.type === "keydown" && event.key === "Enter") {
      event.preventDefault()
    }

    // Don't save if Tab key is pressed (just let it move to next field)
    if (event.type === "keydown" && event.key === "Tab") {
      return
    }

    if (!this.hasNameFieldTarget) return

    const name = this.nameFieldTarget.value
    const qrCodeId = this.getUserLinkId()

    if (!qrCodeId) {
      console.error("❌ No user link ID found")
      return
    }

    console.log("💾 Saving name:", name)

    this.updateUserLink(qrCodeId, { name: name }, this.nameCheckmarkTarget)
  }

  saveEmail(event) {
    // Prevent form submission on Enter key
    if (event.type === "keydown" && event.key === "Enter") {
      event.preventDefault()
    }

    // Don't save if Tab key is pressed (just let it move to next field)
    if (event.type === "keydown" && event.key === "Tab") {
      return
    }

    if (!this.hasEmailFieldTarget) return

    const email = this.emailFieldTarget.value
    const qrCodeId = this.getUserLinkId()

    if (!qrCodeId) {
      console.error("❌ No user link ID found")
      return
    }

    console.log("💾 Saving email:", email)

    this.updateUserLink(qrCodeId, { email: email }, this.emailCheckmarkTarget)
  }

  getUserLinkId() {
    const resultArea = document.getElementById("qr-code-result")
    if (resultArea) {
      const resultDiv = resultArea.querySelector("[data-user-link-id]")
      if (resultDiv) {
        return resultDiv.dataset.qrCodeId
      }
    }
    return null
  }

  async updateUserLink(qrCodeId, data, checkmarkTarget) {
    try {
      const response = await fetch(`/user_links/${qrCodeId}`, {
        method: "PATCH",
        headers: {
          "Content-Type": "application/json",
          "X-CSRF-Token": document.querySelector('[name="csrf-token"]').content
        },
        body: JSON.stringify({ user_link: data })
      })

      if (response.ok) {
        console.log("✅ user link updated successfully")
        this.showCheckmark(checkmarkTarget)
      } else {
        console.error("❌ Failed to update user link:", response.statusText)
      }
    } catch (error) {
      console.error("❌ Error updating user link:", error)
    }
  }

  showCheckmark(checkmarkTarget) {
    if (!checkmarkTarget) return

    // Show checkmark
    checkmarkTarget.classList.remove("hidden")

    // Hide after 2 seconds
    setTimeout(() => {
      checkmarkTarget.classList.add("hidden")
    }, 2000)
  }

  // Share Methods
  shareViaText(event) {
    console.log("📱 Sharing via Text")
    event.preventDefault()

    const url = this.getShareUrl()
    if (!url) {
      alert("No URL to share. Please generate a user link first.")
      return
    }

    const message = `Check out this user link: ${url}`
    const smsUrl = `sms:?&body=${encodeURIComponent(message)}`

    window.location.href = smsUrl
    console.log("✅ Opening SMS with URL:", url)

    // Close FAB after action
    this.closeFab()
  }

  shareViaEmail(event) {
    console.log("📧 Sharing via Email")
    event.preventDefault()

    const url = this.getShareUrl()
    if (!url) {
      alert("No URL to share. Please generate a user link first.")
      return
    }

    const subject = "Check out this user link"
    const body = `I thought you might be interested in this user link:\n\n${url}`
    const mailtoUrl = `mailto:?subject=${encodeURIComponent(subject)}&body=${encodeURIComponent(body)}`

    window.location.href = mailtoUrl
    console.log("✅ Opening email client with URL:", url)

    // Close FAB after action
    this.closeFab()
  }

  shareViaCopyLink(event) {
    console.log("📋 Copying link to clipboard")
    event.preventDefault()

    const url = this.getShareUrl()
    if (!url) {
      alert("No URL to share. Please generate a user link first.")
      return
    }

    navigator.clipboard.writeText(url).then(() => {
      console.log("✅ URL copied to clipboard:", url)
      alert("Link copied to clipboard!")

      // Close FAB after action
      this.closeFab()
    }).catch(err => {
      console.error("❌ Failed to copy URL:", err)
      alert("Failed to copy link. Please try again.")
    })
  }

  getShareUrl() {
    // Prefer friendly URL if available, otherwise use short URL
    if (this.hasFriendlySlugInputTarget && this.friendlySlugInputTarget.value) {
      return this.friendlySlugInputTarget.value
    }

    if (this.hasShortUrlInputTarget && this.shortUrlInputTarget.value) {
      return this.shortUrlInputTarget.value
    }

    return null
  }

  closeFab() {
    const fabCheckbox = document.getElementById("fab-checkbox")
    if (fabCheckbox) {
      fabCheckbox.checked = false
    }
  }
}
