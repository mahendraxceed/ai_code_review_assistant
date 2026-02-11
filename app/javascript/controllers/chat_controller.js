import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "messages", "form", "submitBtn", "emptyState"]
  static values = { url: String }

  connect() {
    this.scrollToBottom()

    // Observe new messages being added (via Turbo Stream) and auto-scroll
    this.observer = new MutationObserver(() => this.scrollToBottom())
    this.observer.observe(this.messagesTarget, { childList: true })
  }

  disconnect() {
    if (this.observer) {
      this.observer.disconnect()
    }
  }

  async send(event) {
    event.preventDefault()

    const message = this.inputTarget.value.trim()
    if (!message) return

    // Hide empty state if present
    this.hideEmptyState()

    // Disable form while sending
    this.setLoading(true)

    // Clear the input
    this.inputTarget.value = ""
    this.autoResize()

    try {
      const response = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
          "X-CSRF-Token": this.csrfToken,
          "Accept": "text/vnd.turbo-stream.html"
        },
        body: `message=${encodeURIComponent(message)}`
      })

      if (!response.ok) {
        throw new Error(`Request failed: ${response.status}`)
      }
    } catch (error) {
      console.error("Chat error:", error)
      // Re-enable so user can retry
    } finally {
      this.setLoading(false)
      this.inputTarget.focus()
    }
  }

  // Allow sending with Enter (Shift+Enter for newline)
  handleKeydown(event) {
    if (event.key === "Enter" && !event.shiftKey) {
      event.preventDefault()
      this.formTarget.requestSubmit()
    }
  }

  // Auto-resize textarea based on content
  autoResize() {
    const input = this.inputTarget
    input.style.height = "auto"
    input.style.height = Math.min(input.scrollHeight, 150) + "px"
  }

  // Fill in a suggestion and submit
  useSuggestion(event) {
    const question = event.currentTarget.dataset.question
    this.inputTarget.value = question
    this.formTarget.requestSubmit()
  }

  // Scroll chat messages to bottom
  scrollToBottom() {
    const container = this.messagesTarget
    container.scrollTop = container.scrollHeight
  }

  hideEmptyState() {
    if (this.hasEmptyStateTarget) {
      this.emptyStateTarget.remove()
    }
  }

  setLoading(loading) {
    this.submitBtnTarget.disabled = loading
    this.inputTarget.disabled = loading

    if (loading) {
      this.submitBtnTarget.classList.add("sending")
    } else {
      this.submitBtnTarget.classList.remove("sending")
    }
  }

  get csrfToken() {
    const meta = document.querySelector("meta[name='csrf-token']")
    return meta ? meta.content : ""
  }
}
