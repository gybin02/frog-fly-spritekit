#!/usr/bin/env node
/**
 * 高精度 CSS → PNG 导出
 * - deviceScaleFactor @3x（视网膜）
 * - 固定 html font-size（替代 vh，保证与 iOS 逻辑分辨率一致）
 * - 透明通道 omitBackground
 * - DOM 测量眼眶坐标 → 生成 AssetLayout.swift
 */
import { chromium } from 'playwright';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, '..');
const HTML = path.join(ROOT, 'index.html');
const OUT = path.join(ROOT, 'FrogFlyGame', 'Resources');
const LAYOUT_SWIFT = path.join(ROOT, 'FrogFlyGame', 'Sources', 'Theme', 'AssetLayout.swift');

/** 逻辑分辨率（与 iPhone 竖屏设计稿一致） */
const VIEWPORT = { width: 390, height: 844 };
/** 导出像素倍率，素材为 @3x */
const PIXEL_SCALE = 3;
/** 对应 index.html 的 font-size: 2.5vh @ 844px */
const FONT_SIZE_PX = VIEWPORT.height * 0.025;

fs.mkdirSync(OUT, { recursive: true });

let measuredLayout = null;

async function createPage(browser) {
  const context = await browser.newContext({
    viewport: VIEWPORT,
    deviceScaleFactor: PIXEL_SCALE,
    reducedMotion: 'reduce',
  });
  const page = await context.newPage();
  return { context, page };
}

async function preparePage(page, theme) {
  await page.goto(`file://${HTML}`, { waitUntil: 'networkidle' });
  await page.evaluate(
    ({ theme, fontSize }) => {
      document.documentElement.style.fontSize = `${fontSize}px`;
      document.body.style.width = '390px';
      document.body.style.height = '844px';
      document.body.style.margin = '0';
      document.body.style.overflow = 'hidden';
      document.body.classList.remove('light', 'dark');
      document.body.classList.add(theme);
      document.querySelectorAll('.screen').forEach((el) => {
        el.style.visibility = 'hidden';
        el.style.opacity = '0';
        el.style.pointerEvents = 'none';
      });
    },
    { theme, fontSize: FONT_SIZE_PX }
  );
  await page.waitForTimeout(350);
}

async function measureFrogLayout(page) {
  measuredLayout = await page.evaluate(() => {
    const player = document.querySelector('.player');
    if (!player) return null;
    const pr = player.getBoundingClientRect();
    const anchorX = pr.left + pr.width / 2;
    const anchorY = pr.bottom;

    function center(sel) {
      const el = player.querySelector(sel);
      if (!el) return { x: 0, y: 0 };
      const r = el.getBoundingClientRect();
      return {
        x: r.left + r.width / 2 - anchorX,
        y: anchorY - (r.top + r.height / 2),
      };
    }

    const leftEye = player.querySelector('.eye--left');
    const pupil = player.querySelector('.pupil');
    const le = leftEye?.getBoundingClientRect();
    const pe = pupil?.getBoundingClientRect();

    return {
      frogWidth: pr.width,
      frogHeight: pr.height,
      leftEye: center('.eye--left'),
      rightEye: center('.eye--right'),
      eyeRadius: le ? le.width / 2 : 18,
      pupilRadius: pe ? Math.max(pe.width, pe.height) / 2 : 4,
    };
  });
}

function writeAssetLayoutSwift() {
  if (!measuredLayout) return;
  const s = PIXEL_SCALE;
  const L = measuredLayout;
  // getBoundingClientRect 为 CSS 逻辑像素，与 iOS 点坐标 1:1，勿除以 PIXEL_SCALE
  const swift = `import CoreGraphics

/// 由 tools/export-png.mjs 根据 DOM 自动测量生成，请勿手改。重新导出素材时会覆盖。
enum AssetLayout {
    /// 位图导出倍率（仅用于 Resources 像素尺寸说明）
    static let exportScale: CGFloat = ${s}

    static let frogReferenceHeight: CGFloat = ${L.frogHeight.toFixed(2)}

    static let leftEyeCenter = CGPoint(x: ${L.leftEye.x.toFixed(2)}, y: ${L.leftEye.y.toFixed(2)})
    static let rightEyeCenter = CGPoint(x: ${L.rightEye.x.toFixed(2)}, y: ${L.rightEye.y.toFixed(2)})
    static let eyeRadius: CGFloat = ${L.eyeRadius.toFixed(2)}
    static let pupilRadius: CGFloat = ${L.pupilRadius.toFixed(2)}
}
`;
  fs.writeFileSync(LAYOUT_SWIFT, swift);
  console.log('  → AssetLayout.swift (DOM measured)');
}

async function exportBackground(page, theme) {
  await page.evaluate(() => {
    document.querySelector('.environment').style.display = '';
    document.querySelector('.player').style.display = 'none';
  });
  await page.waitForTimeout(200);
  await page.screenshot({
    path: path.join(OUT, `bg_${theme}.png`),
    type: 'png',
    animations: 'disabled',
  });
  console.log(`  bg_${theme}.png (@${PIXEL_SCALE}x ${VIEWPORT.width * PIXEL_SCALE}×${VIEWPORT.height * PIXEL_SCALE}px)`);
}

async function exportFrog(page, theme) {
  await page.evaluate(() => {
    document.querySelector('.environment').style.display = 'none';
    const player = document.querySelector('.player');
    Object.assign(player.style, {
      display: 'inline-block',
      position: 'fixed',
      left: '50%',
      bottom: '2em',
      transform: 'translateX(-50%)',
    });
    player.classList.remove('is-active', 'is-shooting-down');
    player.querySelectorAll('.pupil').forEach((p) => {
      p.style.visibility = 'hidden';
    });
  });
  await page.waitForTimeout(250);
  await measureFrogLayout(page);
  await page.locator('.player').screenshot({
    path: path.join(OUT, `frog_${theme}.png`),
    type: 'png',
    omitBackground: true,
    animations: 'disabled',
  });
  console.log(`  frog_${theme}.png`);
}

async function exportTongue(page, theme) {
  await page.evaluate(() => {
    document.querySelector('.environment').style.display = 'none';
    const player = document.querySelector('.player');
    Object.assign(player.style, {
      display: 'inline-block',
      position: 'fixed',
      left: '50%',
      bottom: '40%',
      transform: 'translateX(-50%)',
    });
    player.classList.add('is-active');
    const tongue = player.querySelector('.tongue');
    const inner = player.querySelector('.tongue-inner');
    if (tongue) {
      tongue.style.height = '120px';
      tongue.style.transform = 'rotate(0deg)';
    }
    if (inner) inner.style.transform = 'translateY(0)';
    player.querySelector('.fly.is-dead')?.style.setProperty('visibility', 'hidden');
    player.querySelectorAll('.pupil').forEach((p) => {
      p.style.visibility = 'hidden';
    });
  });
  await page.waitForTimeout(250);
  await page.locator('.player .tongue').screenshot({
    path: path.join(OUT, `tongue_${theme}.png`),
    type: 'png',
    omitBackground: true,
    animations: 'disabled',
  });
  console.log(`  tongue_${theme}.png`);
}

async function exportPupil(page) {
  await page.evaluate(() => {
    document.querySelector('.environment').style.display = 'none';
    const player = document.querySelector('.player');
    Object.assign(player.style, {
      display: 'inline-block',
      position: 'fixed',
      left: '50%',
      top: '50%',
      transform: 'translate(-50%, -50%)',
    });
    document.querySelectorAll('.pupil').forEach((p) => {
      p.style.visibility = 'visible';
      p.style.transform = 'translate(0, 0)';
    });
  });
  await page.waitForTimeout(200);
  await page.locator('.pupil').first().screenshot({
    path: path.join(OUT, 'pupil.png'),
    type: 'png',
    omitBackground: true,
    animations: 'disabled',
  });
  console.log('  pupil.png');
}

async function exportFly(page) {
  await page.evaluate(() => {
    document.querySelector('.environment').style.display = 'none';
    document.querySelector('.player').style.display = 'none';
    const game = document.querySelector('.screen.game');
    Object.assign(game.style, {
      visibility: 'visible',
      opacity: '1',
      pointerEvents: 'none',
      background: 'transparent',
      display: 'block',
      position: 'fixed',
      inset: '0',
    });
    document.querySelectorAll('.path').forEach((p, i) => {
      p.style.visibility = i === 0 ? 'visible' : 'hidden';
      p.style.transform = 'translateX(0)';
      p.classList.add('is-active');
    });
  });
  await page.waitForTimeout(200);
  await page.locator('.path .fly').first().screenshot({
    path: path.join(OUT, 'fly.png'),
    type: 'png',
    omitBackground: true,
    animations: 'disabled',
  });
  console.log('  fly.png');
}

async function main() {
  console.log(`Export @${PIXEL_SCALE}x →`, OUT);
  console.log(`Viewport ${VIEWPORT.width}×${VIEWPORT.height}, font-size ${FONT_SIZE_PX.toFixed(1)}px`);

  const browser = await chromium.launch();
  const { context, page } = await createPage(browser);

  for (const theme of ['light', 'dark']) {
    console.log(`\nTheme: ${theme}`);
    await preparePage(page, theme);
    await exportBackground(page, theme);
    await exportFrog(page, theme);
    await exportTongue(page, theme);
  }

  await preparePage(page, 'light');
  await exportPupil(page);
  await exportFly(page);

  writeAssetLayoutSwift();

  const manifest = {
    pixelScale: PIXEL_SCALE,
    viewport: VIEWPORT,
    fontSizePx: FONT_SIZE_PX,
    layout: measuredLayout,
  };
  fs.writeFileSync(path.join(OUT, 'manifest.json'), JSON.stringify(manifest, null, 2));

  await context.close();
  await browser.close();
  console.log('\nDone. Rebuild iOS app to apply new textures.');
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});
