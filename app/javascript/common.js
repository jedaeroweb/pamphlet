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

        // 푸터 테마 전환 버튼
        document.querySelectorAll('[data-theme-toggle]').forEach(button => {
            button.setAttribute('aria-pressed', theme === 'dark' ? 'true' : 'false')
        })

        // 관리자 화면 등의 기존 드롭다운 선택기(light/dark/auto)
        const stored = getStoredTheme()
        const selected = (stored === 'light' || stored === 'dark') ? stored : 'auto'
        document.querySelectorAll('[data-bs-theme-value]').forEach(button => {
            button.classList.toggle('active', button.getAttribute('data-bs-theme-value') === selected)
        })
        const iconElement = document.querySelector('.current-theme-icon')
        if (iconElement) {
            iconElement.innerHTML = document.querySelector('#theme-selector .dropdown-item[data-bs-theme-value="' + selected + '"] .icon')?.textContent.trim() || ''
        }
    }

    // 클릭은 document 에 한 번만 위임 (turbo:load 때마다 중복 등록되지 않도록)
    document.addEventListener('click', (event) => {
        const toggle = event.target.closest('[data-theme-toggle]')
        if (toggle) {
            const next = document.documentElement.getAttribute('data-bs-theme') === 'dark' ? 'light' : 'dark'
            setStoredTheme(next)
            applyTheme(next)
            return
        }

        const legacy = event.target.closest('[data-bs-theme-value]')
        if (legacy) {
            const value = legacy.getAttribute('data-bs-theme-value')
            if (value === 'light' || value === 'dark') {
                setStoredTheme(value)
            } else {
                localStorage.removeItem('theme')
            }
            applyTheme(getPreferredTheme())
        }
    })

    const initializeTheme = () => applyTheme(getPreferredTheme())

    const setLanguage = (locale) => {
        // 언어 드롭다운의 active 처리
        document.querySelectorAll('#language-selector [data-bs-language-value]').forEach(button => {
            const value = button.getAttribute('data-bs-language-value')
            if (value === locale) {
                button.classList.add('active')
                button.setAttribute('aria-current', 'true')
            } else {
                button.classList.remove('active')
                button.removeAttribute('aria-current')
            }
        })
    }

    const initializeLanguageSelector = () => {
        const selector = document.querySelector('#language-selector')
        if (!selector) return

        // 초기 active 설정: <html lang="..."> 값을 우선 사용하고, 없으면 ko
        const initialLocale =
            (document.documentElement && document.documentElement.getAttribute('lang')) || 'ko'
        setLanguage(initialLocale)

        selector.querySelectorAll('[data-bs-language-value]').forEach(button => {
            button.addEventListener('click', (e) => {
                e.preventDefault()

                const locale = button.getAttribute('data-bs-language-value')
                if (!locale) return

                // 클릭 즉시 active 반영(이후 페이지 이동)
                setLanguage(locale)

                // root_path('/') 로 locale 파라미터를 붙여 이동
                const url = new URL('/', window.location.origin)
                url.searchParams.set('locale', locale)
                window.location.href = url.toString()
            })
        })
    }


    // 직접 고른 적이 없으면 시스템 설정 변경을 따라감
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
        const storedTheme = getStoredTheme()
        if (storedTheme !== 'light' && storedTheme !== 'dark') {
            initializeTheme()
        }
    })

    // Initialize on first load
    initializeTheme();
    initializeLanguageSelector();

    // Initialize on Turbo Drive load
    document.addEventListener('turbo:load', initializeTheme);
    document.addEventListener('turbo:load', initializeLanguageSelector);
})()