import { Controller } from "@hotwired/stimulus"

// 링크가 들어 있는 칸(td) 어디를 눌러도 그 링크로 이동
// <td data-controller="cell-link" data-action="click->cell-link#visit auxclick->cell-link#visit"><a href="...">제목</a></td>
export default class extends Controller {
  connect() {
    this.element.style.cursor = "pointer"
  }

  disconnect() {
    this.element.style.cursor = ""
  }

  visit(event) {
    // 링크 자체를 누른 경우엔 브라우저 기본 동작에 맡긴다
    if (event.target.closest("a, button, input, select, textarea, label")) return
    // 오른쪽 버튼은 무시 (auxclick 은 휠 클릭과 오른쪽 클릭 모두에서 발생)
    if (event.button > 1) return
    // 글자를 드래그해서 선택 중이면 이동하지 않음
    if (window.getSelection().toString().length > 0) return

    const link = this.element.querySelector("a[href]")
    if (!link) return

    // Ctrl/Cmd/Shift 클릭, 휠 클릭은 링크처럼 새 탭으로
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.button === 1) {
      window.open(link.href, "_blank")
    } else {
      link.click()
    }
  }
}
