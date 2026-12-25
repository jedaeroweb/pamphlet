// app/javascript/controllers/login_controller.js
import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static values = { confirm: String }

    connect() {
        // 페이지 로드 시 체크박스 해제
        const checkbox = this.element.querySelector('input[type="checkbox"]')
        if (checkbox) checkbox.checked = false
    }

    handleRememberMe(event) {
        if (event.target.checked) {
            const confirmed = confirm(this.confirmValue)
            if (!confirmed) {
                event.target.checked = false
            }
        }
    }
}
