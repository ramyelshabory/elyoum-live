// Shared theme for the standalone pages (privacy, contact): applies the same
// palette + light/dark mode the visitor picked inside the app (saved in
// localStorage by index.html), so these pages always match the app's colors.
(function () {
  var PALETTES = {
    sims: {
      light: { white1: '#FFFDF6', white2: '#F7EEDA', white3: '#EAE0C2', gold1: '#C9A227', gold2: '#ECD78A', gold3: '#8A6A14', softRgb: '138, 106, 20' },
      dark:  { white1: '#15110A', white2: '#1F1911', white3: '#2C2416', gold1: '#D4AF37', gold2: '#F0DFA0', gold3: '#F0CC6B', softRgb: '212, 175, 55', glassRgb: '31, 25, 17' }
    },
    emerald: {
      light: { white1: '#FFFDF6', white2: '#F2F7F0', white3: '#DCEAD6', gold1: '#2F9E6B', gold2: '#9FDCC0', gold3: '#1F6B49', softRgb: '31, 107, 73' },
      dark:  { white1: '#0E1611', white2: '#162019', white3: '#203027', gold1: '#38B37E', gold2: '#9FDCC0', gold3: '#6EE7B0', softRgb: '56, 179, 126', glassRgb: '22, 32, 25' }
    },
    sapphire: {
      light: { white1: '#FFFDF6', white2: '#EEF2F8', white3: '#D7E1EF', gold1: '#3B6EA8', gold2: '#A7C4E3', gold3: '#234A77', softRgb: '35, 74, 119' },
      dark:  { white1: '#0E131C', white2: '#161F2B', white3: '#20303F', gold1: '#4C86C9', gold2: '#A7C4E3', gold3: '#8FC0F2', softRgb: '76, 134, 201', glassRgb: '22, 31, 43' }
    },
    rose: {
      light: { white1: '#FFFDF6', white2: '#FBEEF0', white3: '#F2D8DC', gold1: '#B8597A', gold2: '#E8AFC0', gold3: '#7E3650', softRgb: '126, 54, 80' },
      dark:  { white1: '#190F14', white2: '#241720', white3: '#33202B', gold1: '#C96D90', gold2: '#E8AFC0', gold3: '#F2A9C4', softRgb: '201, 109, 144', glassRgb: '36, 23, 32' }
    }
  };
  var dark = false, key = 'sims';
  try {
    dark = localStorage.getItem('elyoum_dark') === '1';
    key = localStorage.getItem('elyoum_palette') || 'sims';
  } catch (e) {}
  var p = PALETTES[key] || PALETTES.sims;
  var v = dark ? p.dark : p.light;
  var r = document.documentElement.style;
  r.setProperty('--white-1', v.white1);
  r.setProperty('--white-2', v.white2);
  r.setProperty('--white-3', v.white3);
  r.setProperty('--gold-1', v.gold1);
  r.setProperty('--gold-2', v.gold2);
  r.setProperty('--gold-3', v.gold3);
  r.setProperty('--gold-soft', 'rgba(' + v.softRgb + ', 0.14)');
  r.setProperty('--gold-border', 'rgba(' + v.softRgb + ', 0.30)');
  r.setProperty('--glass-rgb', dark ? v.glassRgb : '255,255,255');
  r.setProperty('--text', dark ? '#F3ECDA' : '#2B2210');
  r.setProperty('--muted', dark ? '#B3A58A' : '#8C7A52');
  var meta = document.querySelector('meta[name="theme-color"]');
  if (meta) meta.setAttribute('content', v.white1);
})();
