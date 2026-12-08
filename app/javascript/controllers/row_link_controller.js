import { Controller } from "@hotwired/stimulus"

// 테이블 행(tr) 어디를 눌러도 상세로 이동
// <tr data-controller="row-link" data-row-link-url-value="/notices/1" data-action="click->row-link#visit">
export default class extends Controller {
  static values = { url: String }

  visit(event) {
    // 행 안의 실제 링크/버튼을 누른 경우엔 그 동작을 그대로 둔다
    if (event.target.closest("a, button, input, select, textarea, label")) return
    // 텍스트를 드래그해서 선택 중이면 이동하지 않음
    if (window.getSelection().toString().length > 0) return

    // Ctrl/Cmd 클릭, 휠 클릭은 새 탭으로
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.button === 1) {
      window.open(this.urlValue, "_blank")
      return
    }

    if (window.Turbo) {
      window.Turbo.visit(this.urlValue)
    } else {
      window.location.href = this.urlValue
    }
  }
}
