import { Controller } from "@hotwired/stimulus"
import { Tooltip } from "bootstrap"

// title 을 Bootstrap 툴팁으로 보여준다 (위치는 data-bs-placement)
// <a title="로그아웃" data-controller="tooltip" data-bs-placement="bottom">
export default class extends Controller {
  connect() {
    this.tooltip = new Tooltip(this.element)
  }

  disconnect() {
    this.tooltip.dispose()
  }
}
