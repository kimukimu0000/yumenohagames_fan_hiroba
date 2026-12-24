// Rails生成時のStimulusサンプル。data-controllerで指定された要素に接続する。
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.element.textContent = "Hello World!"
  }
}
