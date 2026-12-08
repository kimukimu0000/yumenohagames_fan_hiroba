import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "list", "message", "hint", "savedRemoval"]
  static values = { limit: Number }

  connect() {
    this.files = Array.from(this.inputTarget.files)
    this.hintTarget.hidden = false
    this.renderSelection()
    this.checkLimit()
  }

  add() {
    const selected = Array.from(this.inputTarget.files)

    if (selected.length > 0 && this.selectedCount + selected.length > this.limitValue) {
      this.syncFiles()
      this.messageTarget.textContent = this.limitMessage
      return
    }

    this.files.push(...selected)
    this.syncFiles()
    this.renderSelection()
    this.checkLimit()
  }

  remove({ params: { index } }) {
    this.files.splice(index, 1)
    this.syncFiles()
    this.renderSelection()
    this.checkLimit()
    this.inputTarget.focus()
  }

  checkLimit() {
    const message = this.selectedCount > this.limitValue ? this.limitMessage : ""
    this.inputTarget.setCustomValidity(message)
    this.messageTarget.textContent = message
  }

  get selectedCount() {
    return this.files.length + this.savedRemovalTargets.filter(checkbox => !checkbox.checked).length
  }

  get limitMessage() {
    return `画像は保存済みの分も含めて${this.limitValue}枚までです。`
  }

  syncFiles() {
    const transfer = new DataTransfer()
    for (const file of this.files) {
      transfer.items.add(file)
    }
    this.inputTarget.files = transfer.files
  }

  renderSelection() {
    const items = this.files.map((file, index) => {
      const item = document.createElement("li")
      const removeButton = document.createElement("button")
      removeButton.type = "button"
      removeButton.textContent = "取り消す"
      removeButton.setAttribute("aria-label", `${file.name} を取り消す`)
      removeButton.dataset.action = "post-image-picker#remove"
      removeButton.dataset.postImagePickerIndexParam = index
      item.append(file.name, " ", removeButton)
      return item
    })
    this.listTarget.replaceChildren(...items)
    this.listTarget.hidden = items.length === 0
  }
}
