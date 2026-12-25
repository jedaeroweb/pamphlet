import { Controller } from "@hotwired/stimulus"
import { Modal } from "bootstrap"

const DAY = 24 * 60 * 60 * 1000
const HIDE_UNTIL = "demoPopupHideUntil"
const SHOWN = "demoPopupShown"

// 데모 안내 팝업: 브라우저를 열고 처음 본 화면에서 한 번 띄운다.
// '하루 동안 보지 않기'를 체크하고 닫으면 24시간 동안 띄우지 않는다
export default class extends Controller {
    static targets = ["hide"]

    connect() {
        if (!this.shouldShow()) return

        sessionStorage.setItem(SHOWN, "true")
        this.modal = new Modal(this.element)
        this.onHide = () => {
            if (this.hideTarget.checked) localStorage.setItem(HIDE_UNTIL, Date.now() + DAY)
        }
        this.element.addEventListener("hide.bs.modal", this.onHide)
        this.modal.show()
    }

    // 팝업이 열린 채 다른 화면으로 가도 어두운 배경이 남지 않게 정리
    disconnect() {
        if (!this.modal) return
        this.element.removeEventListener("hide.bs.modal", this.onHide)
        this.modal.dispose()
        this.modal = null
        document.querySelectorAll(".modal-backdrop").forEach(backdrop => backdrop.remove())
        document.body.classList.remove("modal-open")
        document.body.removeAttribute("style")
    }

    shouldShow() {
        const hideUntil = Number(localStorage.getItem(HIDE_UNTIL))
        if (hideUntil) {
            if (Date.now() < hideUntil) return false
            localStorage.removeItem(HIDE_UNTIL)
            return true
        }
        return !sessionStorage.getItem(SHOWN)
    }
}
