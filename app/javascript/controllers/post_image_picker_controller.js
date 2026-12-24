// ファイル選択を繰り返して画像を追加し、選択中の一覧と枚数制限をブラウザ側で管理する。
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "list", "message", "hint", "savedRemoval"]
  static values = { limit: Number }

  // フォームに接続したとき、現在の選択を読み込み表示と枚数を初期化する。
  connect() {
    this.files = Array.from(this.inputTarget.files)
    this.hintTarget.hidden = false
    this.renderSelection()
    this.checkLimit()
  }

  // 新たな選択分を以前の選択に追加する。保存済み画像も含めて上限を超える場合は追加を戻す。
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

  // 選択中の画像を1枚取り消し、実際に送信するファイル一覧と画面を同期する。
  remove({ params: { index } }) {
    this.files.splice(index, 1)
    this.syncFiles()
    this.renderSelection()
    this.checkLimit()
    this.inputTarget.focus()
  }

  // 上限超過時はブラウザのフォーム検証メッセージも設定する。
  checkLimit() {
    const message = this.selectedCount > this.limitValue ? this.limitMessage : ""
    this.inputTarget.setCustomValidity(message)
    this.messageTarget.textContent = message
  }

  // 保存済みで削除予定のない画像と、新規選択分の合計枚数を求める。
  get selectedCount() {
    return this.files.length + this.savedRemovalTargets.filter(checkbox => !checkbox.checked).length
  }

  // HTMLのdata属性から渡された上限を使い、エラー文を組み立てる。
  get limitMessage() {
    return `画像は保存済みの分も含めて${this.limitValue}枚までです。`
  }

  // DataTransferでinput.filesを作り直し、選択した全ファイルがフォーム送信に含まれるようにする。
  syncFiles() {
    const transfer = new DataTransfer()
    for (const file of this.files) {
      transfer.items.add(file)
    }
    this.inputTarget.files = transfer.files
  }

  // 選択一覧と取り消しボタンをDOMで構築する。ファイル名はテキストとして表示する。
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
