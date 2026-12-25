import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["galleryImage", "blogImage"]  // 타겟 정의 추가

    connect() {
        // 각 이미지 그룹 독립적으로 처리
        this.loadGalleryImages()
        this.loadBlogImages()
    }

    disconnect() {
        // 컨트롤러가 해제될 때 열려 있는 PhotoSwipe도 정리
        this.photoSwipe?.destroy()
    }

    // 사진 클릭 시 PhotoSwipe로 확대
    async openPhoto(event) {
        // 새 탭/새 창으로 열기는 브라우저 기본 동작 유지
        if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return
        event.preventDefault()
        if (this.openingPhoto || this.photoSwipe) return

        const link = event.currentTarget
        this.openingPhoto = true
        try {
            // PhotoSwipe는 원본 크기가 필요하므로 이미지를 먼저 불러온다
            const image = new Image()
            image.src = link.href
            const [{ default: PhotoSwipe }] = await Promise.all([import("photoswipe"), image.decode()])
            if (!this.element.isConnected) return

            this.photoSwipe = new PhotoSwipe({
                dataSource: [{
                    src: link.href,
                    width: image.naturalWidth,
                    height: image.naturalHeight,
                    alt: link.title
                }],
                index: 0,
                showHideAnimationType: "fade"
            })
            this.photoSwipe.on("destroy", () => { this.photoSwipe = null })
            this.photoSwipe.init()
        } catch {
            // 불러오기에 실패하면 원본 이미지로 이동
            window.location.href = link.href
        } finally {
            this.openingPhoto = false
        }
    }

    // 갤러리 이미지 처리
    loadGalleryImages() {
        // galleryImageTargets가 존재하는 경우에만 처리
        if (this.hasGalleryImageTarget) {
            this.galleryImageTargets.forEach(img => {
                const originalSrc = img.getAttribute('data-original')
                if (originalSrc) {
                    img.src = originalSrc
                    img.removeAttribute('data-original')
                }
            })
        }
    }

    // 블로그 이미지 처리
    loadBlogImages() {
        // blogImageTargets가 존재하는 경우에만 처리
        if (this.hasBlogImageTarget) {
            this.blogImageTargets.forEach(img => {
                const originalSrc = img.getAttribute('data-original')
                if (originalSrc) {
                    img.src = originalSrc
                    img.removeAttribute('data-original')
                }
            })
        }
    }
}

