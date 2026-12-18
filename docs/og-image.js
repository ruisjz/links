// Gera site/og-image.png a partir de docs/og-image.html.
// Precisa do Node.js e do Playwright:  npm i -D playwright && npx playwright install chromium
// Uso (na pasta do repositório):         node docs/og-image.js
const path = require('path');
const { chromium } = require('playwright');

(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1200, height: 630 } });
  await page.goto('file://' + path.resolve(__dirname, 'og-image.html'));
  await page.evaluate(() => document.fonts.ready);
  // A imagem deve ficar abaixo de ~300 KB para o WhatsApp a mostrar. Se passar,
  // reduza as cores (ex.: em https://tinypng.com) antes de fazer commit.
  await page.screenshot({ path: path.resolve(__dirname, '..', 'site', 'og-image.png') });
  await browser.close();
  console.log('site/og-image.png criado');
})();
