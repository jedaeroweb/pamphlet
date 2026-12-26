(() => {
    'use strict'

    const getStoredTheme = () => localStorage.getItem('theme')
    const setStoredTheme = (theme) => localStorage.setItem('theme', theme)
    const systemTheme = () => window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light'

    // 라이트/다크를 직접 고른 적이 없으면(저장값 없음, 예전 'auto' 포함) 시스템 설정을 따름
    const getPreferredTheme = () => {
        const storedTheme = getStoredTheme()
        return (storedTheme === 'light' || storedTheme === 'dark') ? storedTheme : systemTheme()
    }

    const applyTheme = (theme) => {
        document.documentElement.setAttribute('data-bs-theme', theme)

        // 테마 전환 버튼 (사용자·관리자 화면 푸터)
        document.querySelectorAll('[data-theme-toggle]').forEach(button => {
            button.setAttribute('aria-pressed', theme === 'dark' ? 'true' : 'false')
        })
    }

    // 클릭은 document 에 한 번만 위임 (turbo:load 때마다 중복 등록되지 않도록)
    document.addEventListener('click', (event) => {
        const toggle = event.target.closest('[data-theme-toggle]')
        if (toggle) {
            const next = document.documentElement.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark'
            setStoredTheme(next)
            applyTheme(next)
        }
    })

    const initializeTheme = () => applyTheme(getPreferredTheme())

    // 직접 고른 적이 없으면 시스템 설정 변경을 따라감
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
        const storedTheme = getStoredTheme()
        if (storedTheme !== 'light' && storedTheme !== 'dark') {
            initializeTheme()
        }
    })

    // Initialize on first load
    initializeTheme();

    // Initialize on Turbo Drive load
    document.addEventListener('turbo:load', initializeTheme);
})()