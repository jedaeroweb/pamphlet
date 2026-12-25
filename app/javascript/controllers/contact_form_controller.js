import { Controller } from "@hotwired/stimulus"

// 문의하기 폼: 항목별 입력 오류 표시, 필수 확인 전에는 문의하기 버튼 비활성화 + 이유 안내
export default class extends Controller {
    static targets = ["field", "consent", "robot", "submit", "submitWrap"]
    // 버튼이 비활성인 이유 문구 (번역은 화면에서 넘긴다)
    static values = { consentAndRobot: String, consent: String, robot: String }

    connect() {
        // 브라우저 기본 말풍선 대신 항목 아래에 오류를 표시
        this.element.noValidate = true
        this.update()

        // 툴팁을 불러오지 못해도 폼은 동작해야 하므로 따로 불러온다
        import("bootstrap").then(({ Tooltip }) => {
            if (!this.element.isConnected) return
            this.tooltip = new Tooltip(this.submitWrapTarget, { title: () => this.blockedReason, trigger: "hover focus" })
            this.update()
        }).catch(() => {})
    }

    disconnect() {
        this.tooltip?.dispose()
        this.tooltip = null
    }

    get blockedReason() {
        const consent = !this.consentTarget.checked
        const robot = this.hasRobotTarget && this.robotTarget.dataset.verified !== "true"

        if (consent && robot) return this.consentAndRobotValue
        if (consent) return this.consentValue
        if (robot) return this.robotValue
        return ""
    }

    update() {
        const blocked = this.blockedReason !== ""
        this.submitTarget.disabled = blocked

        // 비활성 버튼은 마우스·포커스 이벤트를 받지 못하므로 바깥 요소가 대신 받는다
        if (blocked) {
            this.submitWrapTarget.tabIndex = 0
            this.tooltip?.enable()
        } else {
            this.submitWrapTarget.removeAttribute("tabindex")
            this.tooltip?.hide()
            this.tooltip?.disable()
        }
    }

    validate(event) {
        const invalid = this.fieldTargets.filter(field => !this.check(field))
        if (invalid.length > 0) {
            event.preventDefault()
            invalid[0].focus()
        } else if (this.blockedReason) {
            event.preventDefault()
        }
    }

    // 오류는 제출할 때만 표시한다. 칸을 벗어날 때(blur) 표시하면 버튼이 밀려 클릭이 무시된다
    clear({ target }) {
        this.showError(target, "")
    }

    check(field) {
        let message = ""
        if (field.required && field.value.trim() === "") message = field.dataset.blankMessage
        else if (!field.validity.valid) message = field.dataset.invalidMessage
        this.showError(field, message)
        return message === ""
    }

    showError(field, message) {
        const feedback = document.getElementById(field.getAttribute("aria-describedby"))
        field.classList.toggle("is-invalid", message !== "")
        field.setAttribute("aria-invalid", message !== "")
        feedback.textContent = message
        feedback.hidden = message === ""
    }
}
