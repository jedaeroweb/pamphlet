import { Controller } from "@hotwired/stimulus"

// 연혁 edit in place
// - 카드: 더블클릭하면 수정 폼으로 전환
// - 폼: Esc 취소, Ctrl(⌘)+Enter 저장, 열리면 제목에 포커스
export default class extends Controller {
  static targets = ["editLink", "cancelLink"]

  connect() {
    if (this.element.tagName === "FORM") {
      const input = this.element.querySelector("[autofocus]")
      if (input) {
        input.focus()
        input.setSelectionRange?.(input.value.length, input.value.length)
      }
    }
  }

  edit(event) {
    // 버튼/링크를 더블클릭했거나 글자를 선택하려는 중이면 무시
    if (event.target.closest("a, button, form")) return
    window.getSelection()?.removeAllRanges()
    if (this.hasEditLinkTarget) this.editLinkTarget.click()
  }

  cancel(event) {
    event.preventDefault()
    if (this.hasCancelLinkTarget) this.cancelLinkTarget.click()
  }

  submit(event) {
    event.preventDefault()
    this.element.closest("form")?.requestSubmit()
  }
}
