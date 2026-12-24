// スマホのメニュー開閉。aria-expandedとCSSを連動させ、Turboの画面キャッシュ前に閉じる。
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggle"]

  // 初期表示は閉じた状態。JavaScriptが接続したときだけ折りたたみ用CSSを有効にする。
  connect() {
    this.collapse()
    this.element.classList.add("site-header--collapsible")
  }

  // 接続が外れるときに折りたたみ用クラスを取り除く。
  disconnect() {
    this.element.classList.remove("site-header--collapsible")
  }

  // 開閉状態を反転する。実際の表示・非表示はCSSがaria-expandedを参照する。
  toggleMenu() {
    this.toggleTarget.setAttribute("aria-expanded", String(!this.expanded))
  }

  // 閉じた状態に戻す。Turboがページをキャッシュする前にも呼び出される。
  collapse() {
    this.toggleTarget.setAttribute("aria-expanded", "false")
  }

  // スマホで開いているメニューをEscapeで閉じ、操作ボタンにフォーカスを戻す。
  dismiss() {
    if (!this.expanded || this.toggleTarget.getClientRects().length === 0) return

    this.collapse()
    this.toggleTarget.focus()
  }

  // aria-expanded属性を現在の開閉状態として読み取る。
  get expanded() {
    return this.toggleTarget.getAttribute("aria-expanded") === "true"
  }
}
