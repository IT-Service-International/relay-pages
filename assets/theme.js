/* Apply the saved preference before styles are painted. */
(() => {
  'use strict';
  const key = 'relay.theme.v1';
  const modes = ['auto', 'light', 'dark'];
  const root = document.documentElement;
  let mode = 'auto';
  let media = null;
  let storageAvailable = true;
  try { media = window.matchMedia('(prefers-color-scheme: dark)'); } catch (_) {}
  try {
    const saved = localStorage.getItem(key);
    if (modes.includes(saved)) mode = saved;
  } catch (_) { storageAvailable = false; }
  function apply() {
    const theme = mode === 'auto' ? (media ? (media.matches ? 'dark' : 'light') : 'dark') : mode;
    root.dataset.theme = theme;
    root.dataset.themeMode = mode;
    root.style.colorScheme = theme;
    const meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.content = theme === 'dark' ? '#0A110C' : '#FFFFFF';
  }
  apply();
  if (media?.addEventListener) media.addEventListener('change', apply);
  else if (media?.addListener) media.addListener(apply);
  const labels = {
    en: ['Theme', 'Auto', 'Light', 'Dark', 'Your theme preference cannot be saved in this browser.'],
    ru: ['Тема', 'Авто', 'Светлая', 'Тёмная', 'Не удалось сохранить тему в этом браузере.'],
    de: ['Design', 'Automatisch', 'Hell', 'Dunkel', 'Die Designauswahl kann in diesem Browser nicht gespeichert werden.'],
    nl: ['Thema', 'Automatisch', 'Licht', 'Donker', 'De themakeuze kan niet worden opgeslagen in deze browser.'],
    be: ['Тэма', 'Аўта', 'Светлая', 'Цёмная', 'Не ўдалося захаваць тэму ў гэтым браўзеры.'],
    az: ['Mövzu', 'Avtomatik', 'Açıq', 'Tünd', 'Mövzu seçimini bu brauzerdə saxlamaq mümkün deyil.'],
    ar: ['المظهر', 'تلقائي', 'فاتح', 'داكن', 'تعذر حفظ اختيار المظهر في هذا المتصفح.']
  };
  function init() {
    apply();
    const nav = document.querySelector('body > nav') || document.querySelector('nav');
    if (!nav) return;
    const control = document.createElement('div');
    control.className = 'relay-theme';
    const label = document.createElement('label');
    label.className = 'relay-theme-label';
    label.htmlFor = 'relay-theme-select';
    const select = document.createElement('select');
    select.id = 'relay-theme-select';
    for (const value of modes) {
      const option = document.createElement('option');
      option.value = value;
      select.append(option);
    }
    const status = document.createElement('span');
    status.className = 'relay-theme-status';
    status.setAttribute('role', 'status');
    control.append(label, select, status);
    const language = nav.querySelector('[data-language-menu]');
    const documentLanguages = document.querySelector('.lang:has([data-language-choice])');
    if (language) {
      const preferences = document.createElement('div');
      preferences.className = 'relay-preferences';
      language.replaceWith(preferences);
      preferences.append(language, control);
    } else if (documentLanguages) {
      const preferences = document.createElement('div');
      preferences.className = 'relay-doc-preferences';
      documentLanguages.replaceWith(preferences);
      preferences.append(documentLanguages, control);
    } else nav.append(control);
    function render() {
      const lang = root.lang.split('-')[0];
      const text = labels[lang] || labels.en;
      control.lang = labels[lang] ? lang : 'en';
      control.dir = lang === 'ar' ? 'rtl' : 'ltr';
      label.textContent = text[0];
      [...select.options].forEach((option, i) => { option.textContent = text[i + 1]; });
      select.value = mode;
      status.textContent = storageAvailable ? '' : text[4];
    }
    select.addEventListener('change', () => {
      mode = select.value;
      try { localStorage.setItem(key, mode); storageAvailable = true; }
      catch (_) { storageAvailable = false; }
      apply(); render();
    });
    window.addEventListener('storage', event => {
      if (event.key !== key && event.key !== null) return;
      mode = modes.includes(event.newValue) ? event.newValue : 'auto';
      apply(); render();
    });
    document.addEventListener('relay:languagechange', render);
    render();
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init, {once: true});
  else init();
})();
