import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="image-preview"
export default class extends Controller {
  static targets = ["input", "preview", "previewContainer", "dropzone", "placeholder", "errorMessage", "fileName", "fileSize"]

  connect() {
    // Hide preview container initially if no image
    if (this.hasPreviewContainerTarget && !this.previewTarget.src) {
      this.previewContainerTarget.classList.add("hidden")
    }

    // Setup drag and drop listeners
    if (this.hasDropzoneTarget) {
      this.setupDragAndDrop()
    }
  }

  setupDragAndDrop() {
    // Prevent default drag behaviors
    ['dragenter', 'dragover', 'dragleave', 'drop'].forEach(eventName => {
      this.dropzoneTarget.addEventListener(eventName, this.preventDefaults.bind(this), false)
    })

    // Highlight drop zone when item is dragged over
    ['dragenter', 'dragover'].forEach(eventName => {
      this.dropzoneTarget.addEventListener(eventName, this.highlight.bind(this), false)
    })

    // Remove highlight when item leaves
    ['dragleave', 'drop'].forEach(eventName => {
      this.dropzoneTarget.addEventListener(eventName, this.unhighlight.bind(this), false)
    })

    // Handle dropped files
    this.dropzoneTarget.addEventListener('drop', this.handleDrop.bind(this), false)
  }

  preventDefaults(e) {
    e.preventDefault()
    e.stopPropagation()
  }

  highlight() {
    this.dropzoneTarget.classList.add('border-primary', 'bg-primary/5', 'scale-[1.02]')
  }

  unhighlight() {
    this.dropzoneTarget.classList.remove('border-primary', 'bg-primary/5', 'scale-[1.02]')
  }

  handleDrop(e) {
    const dt = e.dataTransfer
    const file = dt.files[0]

    if (file) {
      // Create a new DataTransfer to set the input files
      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(file)
      this.inputTarget.files = dataTransfer.files

      // Process the file
      this.processFile(file)
    }
  }

  preview(event) {
    const file = event.target.files[0]
    if (file) {
      this.processFile(file)
    }
  }

  processFile(file) {
    // Clear any previous errors
    this.hideError()

    // Validate file type
    const validTypes = ['image/png', 'image/jpeg', 'image/gif', 'image/webp']
    if (!validTypes.includes(file.type)) {
      this.showError('Please select a valid image file (PNG, JPG, GIF, or WebP)')
      this.clear()
      return
    }

    // Validate file size (5MB)
    const maxSize = 5 * 1024 * 1024 // 5MB in bytes
    if (file.size > maxSize) {
      this.showError('Image must be less than 5MB')
      this.clear()
      return
    }

    // Display file information
    if (this.hasFileNameTarget) {
      this.fileNameTarget.textContent = file.name
    }

    if (this.hasFileSizeTarget) {
      this.fileSizeTarget.textContent = this.formatFileSize(file.size)
    }

    // Show preview
    const reader = new FileReader()
    reader.onload = (e) => {
      this.previewTarget.src = e.target.result

      if (this.hasPreviewContainerTarget) {
        this.previewContainerTarget.classList.remove("hidden")
        // Add smooth fade-in animation
        this.previewContainerTarget.style.opacity = '0'
        requestAnimationFrame(() => {
          this.previewContainerTarget.style.transition = 'opacity 0.3s ease-in-out'
          this.previewContainerTarget.style.opacity = '1'
        })
      }

      // Hide placeholder
      if (this.hasPlaceholderTarget) {
        this.placeholderTarget.classList.add("hidden")
      }
    }
    reader.readAsDataURL(file)
  }

  formatFileSize(bytes) {
    if (bytes === 0) return '0 Bytes'

    const k = 1024
    const sizes = ['Bytes', 'KB', 'MB', 'GB']
    const i = Math.floor(Math.log(bytes) / Math.log(k))

    return Math.round((bytes / Math.pow(k, i)) * 100) / 100 + ' ' + sizes[i]
  }

  showError(message) {
    if (this.hasErrorMessageTarget) {
      this.errorMessageTarget.textContent = message
      this.errorMessageTarget.classList.remove("hidden")
    }
  }

  hideError() {
    if (this.hasErrorMessageTarget) {
      this.errorMessageTarget.classList.add("hidden")
    }
  }

  clear() {
    // Clear file input
    this.inputTarget.value = ""

    // Clear preview
    this.previewTarget.src = ""

    // Clear file information
    if (this.hasFileNameTarget) {
      this.fileNameTarget.textContent = ""
    }

    if (this.hasFileSizeTarget) {
      this.fileSizeTarget.textContent = ""
    }

    // Hide preview container with fade-out
    if (this.hasPreviewContainerTarget) {
      this.previewContainerTarget.style.transition = 'opacity 0.2s ease-in-out'
      this.previewContainerTarget.style.opacity = '0'
      setTimeout(() => {
        this.previewContainerTarget.classList.add("hidden")
      }, 200)
    }

    // Show placeholder
    if (this.hasPlaceholderTarget) {
      this.placeholderTarget.classList.remove("hidden")
    }

    // Clear errors
    this.hideError()
  }

  triggerFileInput() {
    this.inputTarget.click()
  }
}
