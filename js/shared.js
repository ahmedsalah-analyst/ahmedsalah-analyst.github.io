/* ═══════════════════════════════════════════════
   shared.js — Functions used across all pages
   ═══════════════════════════════════════════════ */

// ── Dark Mode ──────────────────────────────────
function toggleDarkMode() {
    document.documentElement.classList.toggle('dark');
    const isDark = document.documentElement.classList.contains('dark');
    localStorage.setItem('darkMode', isDark);
    const icon = document.getElementById('dark-icon');
    if (icon) icon.className = isDark ? 'fas fa-sun' : 'fas fa-moon';
}

// Sync icon with stored preference (called after DOM is ready)
function initDarkIcon() {
    if (localStorage.getItem('darkMode') === 'true') {
        const icon = document.getElementById('dark-icon');
        if (icon) icon.className = 'fas fa-sun';
    }
}

// ── Language Switcher ──────────────────────────
// Each page defines its own T object and currentLang variable,
// then calls applyLanguage(T, currentLang) and toggleLanguage(T).

function applyLanguage(T, lang) {
    localStorage.setItem('lang', lang);
    document.documentElement.lang = lang;
    document.documentElement.dir = lang === 'ar' ? 'rtl' : 'ltr';

    const t = T[lang];
    document.querySelectorAll('[data-i18n]').forEach(el => {
        const key = el.getAttribute('data-i18n');
        if (!t || !t[key]) return;
        if (el.tagName === 'TEXTAREA' || el.tagName === 'INPUT') el.placeholder = t[key];
        else el.textContent = t[key];
    });

    document.querySelectorAll('[data-wa]').forEach(a => {
        const msg = t && t[a.getAttribute('data-wa')];
        if (msg) a.href = 'https://wa.me/201146433483?text=' + encodeURIComponent(msg);
    });

    const btn = document.getElementById('lang-toggle');
    if (btn) btn.textContent = lang === 'en' ? 'العربية' : 'English';
}

// ── Progress Bar ───────────────────────────────
window.addEventListener('scroll', () => {
    const bar = document.getElementById('progress-bar');
    if (!bar) return;
    const winScroll = document.body.scrollTop || document.documentElement.scrollTop;
    const height = document.documentElement.scrollHeight - document.documentElement.clientHeight;
    bar.style.width = (winScroll / height * 100) + '%';
});

// ── Init on DOM ready ──────────────────────────
document.addEventListener('DOMContentLoaded', initDarkIcon);
