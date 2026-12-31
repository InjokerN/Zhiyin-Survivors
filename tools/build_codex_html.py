# -*- coding: utf-8 -*-
import base64
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DATA_PATH = ROOT / "tools" / "codex_data.json"
ICON_PATH = ROOT / "assets" / "icon.png"
OUT_PATH = ROOT / "docs" / "zhiyin-codex.html"

HTML_TEMPLATE = r"""<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1.0" />
<link rel="icon" type="image/png" href="__ICON_DATA_URI__" />
<title>《只因幸存者》v__VERSION__ 官方源码实测图鉴</title>
<style>
  :root {
    --bg: #160c14;
    --bg-2: #22131e;
    --card: #281723;
    --card-hi: #341e2e;
    --line: rgba(255, 216, 77, 0.22);
    --text: #fff7dc;
    --muted: #cbb8a8;
    --gold: #ffd84d;
    --cyan: #60faff;
    --pink: #ff5ca8;
    --green: #6dff9d;
    --red: #ff645c;
    --purple: #c58cff;
    --blue: #70b7ff;
  }
  * { box-sizing: border-box; }
  body {
    margin: 0;
    font-family: "Microsoft YaHei", "PingFang SC", system-ui, -apple-system, sans-serif;
    background: radial-gradient(circle at 20% 0%, #3a1a2e 0%, var(--bg) 48%, #0f070e 100%);
    color: var(--text);
    line-height: 1.5;
  }
  header {
    padding: 24px 20px 16px;
    border-bottom: 1px solid var(--line);
    background: linear-gradient(180deg, rgba(255, 216, 77, 0.08), transparent);
  }
  .wrap { max-width: 1420px; margin: 0 auto; }
  .hero-top {
    display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 16px;
  }
  h1 {
    margin: 0; font-size: 28px; letter-spacing: 1px; color: var(--gold);
    text-shadow: 0 2px 14px rgba(255, 216, 77, 0.28);
  }
  .subtitle { color: var(--muted); font-size: 13px; margin-top: 4px; }
  .search-box {
    flex: 1 1 320px; max-width: 460px; position: relative;
  }
  .search-box input {
    width: 100%; padding: 10px 14px; border-radius: 999px;
    border: 1px solid var(--line); background: #120911; color: var(--text);
    font-size: 14px; outline: none;
  }
  .search-box input:focus { border-color: var(--gold); box-shadow: 0 0 0 3px rgba(255, 216, 77, 0.14); }
  #global-hits {
    margin-top: 10px; display: none; background: #1a0f18; border: 1px solid var(--line);
    border-radius: 12px; padding: 10px; max-height: 260px; overflow-y: auto;
  }
  .hit-row {
    display: flex; justify-content: space-between; align-items: center;
    padding: 6px 10px; border-radius: 8px; cursor: pointer; font-size: 13px;
  }
  .hit-row:hover { background: var(--card-hi); }
  .kpi-strip {
    display: flex; flex-wrap: wrap; gap: 8px; margin-top: 14px;
  }
  .kpi {
    background: rgba(255, 255, 255, 0.04); border: 1px solid rgba(255, 255, 255, 0.10);
    border-radius: 10px; padding: 6px 12px; font-size: 12px; color: var(--muted);
  }
  .kpi b { color: var(--gold); font-size: 14px; margin-right: 4px; }
  nav.tabs {
    position: sticky; top: 0; z-index: 20;
    background: rgba(22, 12, 20, 0.94); backdrop-filter: blur(8px);
    border-bottom: 1px solid var(--line); padding: 10px 20px;
  }
  .tab-bar { display: flex; flex-wrap: wrap; gap: 8px; }
  .tab-btn {
    padding: 8px 16px; border-radius: 999px; border: 1px solid var(--line);
    background: transparent; color: var(--text); cursor: pointer; font-size: 13px;
    transition: all 0.15s;
  }
  .tab-btn.active {
    background: var(--gold); color: #1b0e13; font-weight: 700; border-color: var(--gold);
  }
  main { padding: 20px; }
  .panel { display: none; }
  .panel.active { display: block; }
  .controls {
    display: flex; flex-wrap: wrap; gap: 10px; align-items: center;
    background: var(--bg-2); border: 1px solid var(--line); border-radius: 12px;
    padding: 12px 14px; margin-bottom: 16px;
  }
  .controls label { font-size: 12px; color: var(--muted); display: flex; align-items: center; gap: 6px; }
  .controls select, .controls input[type="text"] {
    background: #140a12; color: var(--text); border: 1px solid var(--line);
    border-radius: 8px; padding: 6px 10px; font-size: 13px;
  }
  .grid {
    display: grid; grid-template-columns: repeat(auto-fill, minmax(310px, 1fr)); gap: 14px;
  }
  .card {
    background: var(--card); border: 1px solid rgba(255, 255, 255, 0.09);
    border-radius: 14px; padding: 14px; display: flex; flex-direction: column; gap: 8px;
    transition: transform 0.12s, border-color 0.12s;
  }
  .card:hover { border-color: rgba(255, 216, 77, 0.45); transform: translateY(-1px); }
  .card.flash { border-color: var(--cyan) !important; box-shadow: 0 0 0 3px rgba(96, 250, 255, 0.35); }
  .card-head { display: flex; justify-content: space-between; align-items: flex-start; gap: 8px; }
  .card-title { font-size: 16px; font-weight: 700; color: #fff; }
  .badge {
    display: inline-block; padding: 2px 8px; border-radius: 999px; font-size: 11px;
    border: 1px solid rgba(255,255,255,0.18); background: rgba(255,255,255,0.06); color: var(--text);
    white-space: nowrap;
  }
  .b-gold { border-color: var(--gold); color: var(--gold); background: rgba(255,216,77,0.12); }
  .b-cyan { border-color: var(--cyan); color: var(--cyan); background: rgba(96,250,255,0.10); }
  .b-pink { border-color: var(--pink); color: var(--pink); background: rgba(255,92,168,0.12); }
  .b-red { border-color: var(--red); color: var(--red); background: rgba(255,100,92,0.12); }
  .b-green { border-color: var(--green); color: var(--green); background: rgba(109,255,157,0.12); }
  .b-blue { border-color: var(--blue); color: var(--blue); background: rgba(112,183,255,0.12); }
  .b-purple { border-color: var(--purple); color: var(--purple); background: rgba(197,140,255,0.12); }
  .muted { color: var(--muted); font-size: 12px; }
  .bar-row { display: grid; grid-template-columns: 42px 1fr 48px; gap: 8px; align-items: center; font-size: 12px; }
  .bar { height: 7px; border-radius: 99px; background: rgba(255,255,255,0.08); overflow: hidden; }
  .bar > i { display: block; height: 100%; background: linear-gradient(90deg, var(--cyan), var(--gold)); }
  .link { color: var(--cyan); cursor: pointer; text-decoration: underline; text-underline-offset: 2px; }
  table { width: 100%; border-collapse: collapse; font-size: 13px; background: var(--card); border-radius: 12px; overflow: hidden; }
  th, td { padding: 8px 10px; border-bottom: 1px solid rgba(255,255,255,0.07); text-align: left; vertical-align: top; }
  th { background: #1d1019; color: var(--gold); cursor: pointer; user-select: none; white-space: nowrap; }
  .table-wrap { overflow-x: auto; border: 1px solid var(--line); border-radius: 12px; margin-bottom: 18px; }
  .sub-tabs { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 12px; }
  .sub-btn {
    padding: 5px 12px; border-radius: 8px; border: 1px solid var(--line);
    background: #1a0f18; color: var(--muted); cursor: pointer; font-size: 12px;
  }
  .sub-btn.active { background: var(--pink); color: #fff; border-color: var(--pink); font-weight: 700; }
  .pill-row { display: flex; flex-wrap: wrap; gap: 5px; }
  .section-title { font-size: 18px; color: var(--gold); margin: 20px 0 10px; }
  footer { text-align: center; color: var(--muted); font-size: 12px; padding: 24px 16px; border-top: 1px solid var(--line); margin-top: 28px; }
</style>
</head>
<body>
<header>
  <div class="wrap">
    <div class="hero-top">
      <div style="display:flex;align-items:center;gap:14px">
        <img src="__ICON_DATA_URI__" alt="只因幸存者 Logo" style="width:56px;height:56px;border-radius:14px;flex:none;box-shadow:0 4px 14px rgba(0,0,0,0.45)" />
        <div>
          <h1>《__GAME_NAME__》v__VERSION__ 官方源码实测图鉴</h1>
          <div class="subtitle">Godot 4.8 无头实测导出 · 全离线单文件 · 零外部依赖 · 数据直接源自游戏真实脚本</div>
        </div>
      </div>
      <div class="search-box">
        <input id="global-search" type="text" placeholder="全局即时搜索：角色 / 敌人 / 武器 / 饰品 / 圣物 / 天赋 / 事件..." />
      </div>
    </div>
    <div id="global-hits"></div>
    <div class="kpi-strip" id="kpi-strip"></div>
  </div>
</header>

<nav class="tabs">
  <div class="wrap tab-bar">
    <button class="tab-btn active" data-tab="heroes">角色图鉴 (9)</button>
    <button class="tab-btn" data-tab="enemies">敌人与 Boss (41+14+5)</button>
    <button class="tab-btn" data-tab="weapons">武器与进化 (60+49)</button>
    <button class="tab-btn" data-tab="accessories">配件饰品 (102)</button>
    <button class="tab-btn" data-tab="growth">圣物·天赋·补给 (18+86+3)</button>
    <button class="tab-btn" data-tab="systems">羁绊与系统机制</button>
  </div>
</nav>

<main class="wrap">
  <section id="tab-heroes" class="panel active"></section>
  <section id="tab-enemies" class="panel"></section>
  <section id="tab-weapons" class="panel"></section>
  <section id="tab-accessories" class="panel"></section>
  <section id="tab-growth" class="panel"></section>
  <section id="tab-systems" class="panel"></section>
</main>

<footer>
  由 <code>tools/export_codex.gd</code> + <code>tools/build_codex_html.py</code> 自动构建，并通过 <code>tools/verify_codex.py</code> 严格校验。
</footer>

<script id="codex-data" type="application/json">__JSON_DATA__</script>
<script>
(function() {
  const DATA = JSON.parse(document.getElementById('codex-data').textContent);
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));

  // Tab switching
  function switchTab(tab, focusId) {
    $$('.tab-btn').forEach(b => b.classList.toggle('active', b.dataset.tab === tab));
    $$('.panel').forEach(p => p.classList.toggle('active', p.id === 'tab-' + tab));
    if (focusId) {
      if (tab === 'enemies' && focusId.startsWith('enemy-')) {
        enemyCat = 'all'; enemyQ = '';
        if ($('#en-cat')) $('#en-cat').value = 'all';
        if ($('#en-q')) $('#en-q').value = '';
        updateEnemyBody();
      } else if (tab === 'weapons' && focusId.startsWith('weapon-')) {
        wSyn = 'all'; wTag = 'all'; wEvo = 'all'; wQ = '';
        if ($('#w-syn')) $('#w-syn').value = 'all';
        if ($('#w-tag')) $('#w-tag').value = 'all';
        if ($('#w-evo')) $('#w-evo').value = 'all';
        if ($('#w-q')) $('#w-q').value = '';
        updateWeaponBody();
      } else if (tab === 'accessories' && focusId.startsWith('acc-')) {
        aSyn = 'all'; aFilter = 'all'; aQ = '';
        if ($('#a-syn')) $('#a-syn').value = 'all';
        if ($('#a-filter')) $('#a-filter').value = 'all';
        if ($('#a-q')) $('#a-q').value = '';
        updateAccessoryBody();
      } else if (tab === 'growth') {
        if (focusId.startsWith('talent-')) {
          gSub = 'talents'; tRar = 'all'; tQ = '';
          renderGrowth();
        } else if (focusId.startsWith('relic-')) {
          gSub = 'relics';
          renderGrowth();
        }
      }
      setTimeout(() => {
        const el = document.getElementById(focusId);
        if (el) {
          el.scrollIntoView({ behavior: 'smooth', block: 'center' });
          el.classList.remove('flash');
          void el.offsetWidth;
          el.classList.add('flash');
          setTimeout(() => el.classList.remove('flash'), 1800);
        }
      }, 40);
    }
  }
  window.codexJump = switchTab;
  $$('.tab-btn').forEach(b => b.addEventListener('click', () => switchTab(b.dataset.tab)));

  // KPI strip
  const kpis = [
    ['角色', DATA.heroes.length], ['敌人', DATA.enemies.length], ['词缀', DATA.affixes.length],
    ['Boss', DATA.bosses.length], ['武器', DATA.weapons.length], ['进化', DATA.recipes.length],
    ['饰品', DATA.accessories.length], ['圣物', DATA.relics.length], ['天赋', DATA.talents.length],
    ['羁绊', DATA.synergies.length], ['事件', DATA.events.length], ['悬赏', DATA.bounties.length]
  ];
  $('#kpi-strip').innerHTML = kpis.map(([k, v]) => `<div class="kpi"><b>${v}</b>${k}</div>`).join('');

  // Global search
  const searchInput = $('#global-search');
  const hitsBox = $('#global-hits');
  const index = [];
  DATA.heroes.forEach(h => index.push({ t: 'heroes', id: 'hero-' + h.id, label: h.name, cat: '角色', sub: h.title }));
  DATA.enemies.forEach(e => index.push({ t: 'enemies', id: 'enemy-' + e.id, label: e.name, cat: '敌人', sub: e.ai_desc }));
  DATA.bosses.forEach(b => index.push({ t: 'enemies', id: 'boss-' + b.stage, label: b.name, cat: 'Boss', sub: '第' + b.stage + '关' }));
  DATA.weapons.forEach(w => index.push({ t: 'weapons', id: 'weapon-' + w.id, label: w.name, cat: '武器', sub: (w.evolution ? w.evolution.evo_name + ' ' : '') + w.info }));
  DATA.accessories.forEach(a => index.push({ t: 'accessories', id: 'acc-' + a.id, label: a.name, cat: '饰品', sub: a.info }));
  DATA.relics.forEach(r => index.push({ t: 'growth', id: 'relic-' + r.id, label: r.name, cat: '圣物', sub: r.desc }));
  DATA.talents.forEach(t => index.push({ t: 'growth', id: 'talent-' + t.id, label: t.name, cat: '天赋', sub: t.desc }));
  DATA.events.forEach(e => index.push({ t: 'systems', id: 'event-' + e.id, label: e.name, cat: '事件', sub: e.desc }));

  searchInput.addEventListener('input', () => {
    const q = searchInput.value.trim().toLowerCase();
    if (!q) { hitsBox.style.display = 'none'; hitsBox.innerHTML = ''; return; }
    const hits = index.filter(x => (x.label + ' ' + x.sub).toLowerCase().includes(q)).slice(0, 40);
    hitsBox.style.display = 'block';
    if (!hits.length) { hitsBox.innerHTML = '<div class="muted">未找到匹配项</div>'; return; }
    hitsBox.innerHTML = `<div class="muted" style="margin-bottom:6px">共命中 ${hits.length} 条（最多展示 40 条）</div>` +
      hits.map(h => `<div class="hit-row" onclick="codexJump('${h.t}','${h.id}')"><span><b>${esc(h.label)}</b> <span class="badge">${h.cat}</span></span><span class="muted">${esc(h.sub).slice(0, 48)}</span></div>`).join('');
  });

  // 1. HEROES
  let heroSortCol = 'id', heroSortDir = 1;
  function renderHeroes() {
    const host = $('#tab-heroes');
    const cards = DATA.heroes.map(h => {
      const hpPct = Math.round(h.base_hp / 140 * 100);
      const defPct = Math.round(h.base_def / 4 * 100);
      const spdPct = Math.round(h.speed_px / 280 * 100);
      const pConst = Object.entries(h.passive_constants || {}).map(([k,v]) => `${k}: ${v}`).join(' · ');
      return `<article class="card" id="hero-${h.id}" style="border-left:4px solid ${esc(h.color)}">
        <div class="card-head">
          <div>
            <div class="card-title" style="color:var(--text)">${esc(h.name)}</div>
            <div class="muted">${esc(h.title)} · ${esc(h.faction)} · 演出：${esc(h.stage_act_name)}</div>
          </div>
          <span class="badge ${h.unlock_cost ? 'b-gold' : 'b-green'}">${h.unlock_cost ? h.unlock_cost + ' 金羽毛' : '初始解锁'}</span>
        </div>
        <div class="bar-row"><span>生命</span><div class="bar"><i style="width:${hpPct}%"></i></div><span>${h.base_hp}</span></div>
        <div class="bar-row"><span>防御</span><div class="bar"><i style="width:${defPct}%"></i></div><span>${h.base_def} (${h.base_dr_pct}%)</span></div>
        <div class="bar-row"><span>移速</span><div class="bar"><i style="width:${spdPct}%"></i></div><span>${h.speed_px}</span></div>
        <div class="muted">体型倍率：${h.size_mult}×${pConst ? ' · 被动常量：' + esc(pConst) : ''}</div>
        <div style="font-size:13px"><span class="badge b-green">增益</span> ${esc(h.benefit)}</div>
        <div style="font-size:13px"><span class="badge b-red">代价</span> ${esc(h.trade)}</div>
        <div class="muted">初始武器：<span class="link" onclick="codexJump('weapons','weapon-${h.starter_weapon_id}')">${esc(h.starter_weapon_name)}</span>${h.starter_evo_material_id >= 0 ? ` → 材料 <span class="link" onclick="codexJump('accessories','acc-${h.starter_evo_material_id}')">${esc(h.starter_evo_material_name)}</span> → <b>${esc(h.starter_evo_name)}</b>` : ''}</div>
      </article>`;
    }).join('');
    host.innerHTML = `<div class="grid">${cards}</div>
      <h2 class="section-title">角色全属性对比表（点击表头排序）</h2>
      <div class="table-wrap"><table id="hero-table"><thead><tr>
        <th data-hsort="name">角色</th><th data-hsort="faction">阵营</th><th data-hsort="unlock_cost">解锁</th>
        <th data-hsort="base_hp">HP</th><th data-hsort="base_def">防御(减伤)</th><th data-hsort="speed_px">移速</th>
        <th data-hsort="size_mult">体型</th><th>初始武器</th><th>专场演出</th>
      </tr></thead><tbody id="hero-tbody"></tbody></table></div>`;
    $$('#hero-table th[data-hsort]').forEach(th => th.onclick = () => {
      const col = th.dataset.hsort;
      if (heroSortCol === col) heroSortDir *= -1;
      else { heroSortCol = col; heroSortDir = -1; }
      updateHeroTable();
    });
    updateHeroTable();
  }
  function updateHeroTable() {
    $$('#hero-table th[data-hsort]').forEach(th => {
      const base = th.dataset.label || (th.dataset.label = th.textContent);
      th.textContent = th.dataset.hsort === heroSortCol ? base + (heroSortDir > 0 ? ' ▲' : ' ▼') : base;
    });
    const list = [...DATA.heroes].sort((a,b) => {
      const av = a[heroSortCol], bv = b[heroSortCol];
      if (typeof av === 'string') return av.localeCompare(bv, 'zh') * heroSortDir;
      return (av - bv) * heroSortDir;
    });
    $('#hero-tbody').innerHTML = list.map(h => `<tr>
      <td><span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:${esc(h.color)};margin-right:6px"></span><b>${esc(h.name)}</b></td>
      <td>${esc(h.faction)}</td><td>${h.unlock_cost || '免费'}</td>
      <td>${h.base_hp}</td><td>${h.base_def} (${h.base_dr_pct}%)</td>
      <td>${h.speed_px} (${Math.round(h.speed_mult*100)}%)</td><td>${h.size_mult}×</td>
      <td>${esc(h.starter_weapon_name)}</td><td>${esc(h.stage_act_name)}</td>
    </tr>`).join('');
  }

  // 2. ENEMIES + AFFIXES + BOSSES + STAGES
  let enemyStage = 1, enemyDanger = 0, enemyCat = 'all', enemyQ = '', enemySortCol = 'id', enemySortDir = 1;
  function renderEnemies() {
    const host = $('#tab-enemies');
    const affixCards = DATA.affixes.map(a => `<div class="card">
      <div class="card-head"><span class="card-title" style="color:${esc(a.color)}">${esc(a.name)}</span><span class="badge">#${a.id}</span></div>
      <div class="muted">${esc(a.effect_desc)}</div>
    </div>`).join('');
    const bossCards = DATA.bosses.map(b => `<div class="card" id="boss-${b.stage}">
      <div class="card-head"><span class="card-title">第 ${b.stage} 关 · ${esc(b.name)}</span><span class="badge b-gold">HP ${b.hp}</span></div>
      <div class="muted">基础攻 ${b.base_atk} · 防御 ${b.base_def} · 移速 ${b.speed_mult}× · 体型 ${b.size_mult}× · 登场 ${b.spawn_sec}s · 击杀奖 ${b.kill_reward} / 掉落 ${b.corn_drop}</div>
      <div style="font-size:13px">${esc(b.phases_and_skills)}</div>
    </div>`).join('');
    const stageRows = DATA.stages.map(s => `<tr>
      <td>第 ${s.stage} 关</td><td>${esc(s.act_name)}</td><td><b>${esc(s.name)}</b></td>
      <td>${s.duration}s</td><td>${s.spawn_budget}</td><td>×${s.hp_mult}</td><td>×${s.speed_mult}</td>
      <td>${s.burst_count}</td><td>${s.boss_name ? '<span class="badge b-gold">' + esc(s.boss_name) + '</span>' : '—'}</td>
    </tr>`).join('');
    host.innerHTML = `<div class="controls">
        <label>关卡：<b id="en-stage-lbl" style="color:var(--gold)">第 ${enemyStage} 关</b> <input id="en-stage" type="range" min="1" max="25" value="${enemyStage}" /></label>
        <label>出道考核：<b id="en-danger-lbl" style="color:var(--pink)">危险 ${enemyDanger}</b> <input id="en-danger" type="range" min="0" max="5" value="${enemyDanger}" /></label>
        <select id="en-cat"><option value="all">全部分类</option><option value="普通">普通</option><option value="衍生">衍生</option><option value="Boss">Boss</option></select>
        <input id="en-q" type="text" placeholder="筛选敌人名称或机制..." value="${esc(enemyQ)}" />
      </div>
      <div class="table-wrap"><table id="en-table"><thead><tr>
        <th data-esort="name">敌人</th><th data-esort="first_stage">首登</th>
        <th data-esort="hp">实时 HP</th><th data-esort="ehp">有效血量 EHP</th>
        <th data-esort="atk">攻击</th><th data-esort="def">防御</th><th data-esort="spd">移速</th>
        <th>AI 行为与技能</th>
      </tr></thead><tbody id="en-body"></tbody></table></div>
      <h2 class="section-title">14 种精英词缀（基础加成：HP ×1.35 / ATK ×1.25 / DEF +3）</h2><div class="grid">${affixCards}</div>
      <h2 class="section-title">5 位 Boss 档案</h2><div class="grid">${bossCards}</div>
      <h2 class="section-title">25 关五幕节奏表</h2><div class="table-wrap"><table><thead><tr><th>关卡</th><th>幕次</th><th>名称</th><th>时长</th><th>刷怪量</th><th>HP 倍率</th><th>移速倍率</th><th>突发数</th><th>Boss</th></tr></thead><tbody>${stageRows}</tbody></table></div>`;
    $('#en-cat').value = enemyCat;
    $('#en-stage').addEventListener('input', ev => { enemyStage = +ev.target.value; $('#en-stage-lbl').textContent = '第 ' + enemyStage + ' 关'; updateEnemyBody(); });
    $('#en-danger').addEventListener('input', ev => { enemyDanger = +ev.target.value; $('#en-danger-lbl').textContent = '危险 ' + enemyDanger; updateEnemyBody(); });
    $('#en-cat').addEventListener('change', ev => { enemyCat = ev.target.value; updateEnemyBody(); });
    $('#en-q').addEventListener('input', ev => { enemyQ = ev.target.value.trim().toLowerCase(); updateEnemyBody(); });
    $$('#en-table th[data-esort]').forEach(th => th.onclick = () => {
      const col = th.dataset.esort;
      if (enemySortCol === col) enemySortDir *= -1;
      else { enemySortCol = col; enemySortDir = -1; }
      updateEnemyBody();
    });
    updateEnemyBody();
  }
  function updateEnemyBody() {
    const sIdx = enemyStage - 1;
    const hpMult = 1 + 0.16 * sIdx + 0.015 * sIdx * sIdx;
    const dHp = 1 + 0.12 * enemyDanger;
    const dAtk = 1 + 0.12 * enemyDanger;
    const dSpd = 1 + 0.03 * enemyDanger;
    const spdMult = (1 + 0.018 * sIdx) * dSpd;
    $$('#en-table th[data-esort]').forEach(th => {
      const base = th.dataset.label || (th.dataset.label = th.textContent);
      th.textContent = th.dataset.esort === enemySortCol ? base + (enemySortDir > 0 ? ' ▲' : ' ▼') : base;
    });
    const computed = DATA.enemies.filter(e => {
      if (enemyCat !== 'all' && e.category !== enemyCat) return false;
      if (enemyQ && !(e.name + ' ' + e.ai_desc).toLowerCase().includes(enemyQ)) return false;
      return true;
    }).map(e => {
      const hp = e.id === 13 ? Math.round(1800 * dHp) : Math.max(1, Math.round(e.base_hp * hpMult * dHp));
      const def = e.base_def + Math.floor(sIdx / 6) + enemyDanger;
      const ehp = Math.round(hp * (20 + def) / 20);
      const atk = Math.max(4, Math.round(e.base_atk * (1 + 0.055 * sIdx) * dAtk));
      const spd = Math.round(e.speed * spdMult);
      return { ...e, hp, def, ehp, atk, spd };
    });
    computed.sort((a,b) => {
      const av = a[enemySortCol], bv = b[enemySortCol];
      if (typeof av === 'string') return av.localeCompare(bv, 'zh') * enemySortDir;
      return (av - bv) * enemySortDir;
    });
    $('#en-body').innerHTML = computed.map(e => `<tr id="enemy-${e.id}">
      <td><b>${esc(e.name)}</b> <span class="badge">${e.category}</span></td>
      <td>${e.first_stage > 0 ? '第' + e.first_stage + '关' : '衍生'}</td>
      <td><b>${e.hp}</b></td><td>${e.ehp}</td><td>${e.atk}</td><td>${e.def}</td><td>${e.spd}</td>
      <td class="muted">${esc(e.ai_desc)}</td>
    </tr>`).join('');
  }

  // 3. WEAPONS
  let wSyn = 'all', wTag = 'all', wEvo = 'all', wSort = 'id', wQ = '';
  function renderWeapons() {
    const host = $('#tab-weapons');
    host.innerHTML = `<div class="controls">
        <select id="w-syn"><option value="all">全部羁绊</option>${DATA.synergies.map(s => `<option value="${s.id}">${esc(s.name)}</option>`).join('')}</select>
        <select id="w-tag"><option value="all">全部标签</option><option value="MELEE">近战</option><option value="RANGED">远程</option><option value="AREA">范围</option><option value="EXPLOSIVE">爆炸</option><option value="FIRE">火焰</option><option value="SUMMON">召唤</option></select>
        <select id="w-evo"><option value="all">全部武器</option><option value="evo">可进化 (46)</option><option value="starter">角色初始</option></select>
        <select id="w-sort"><option value="id">默认排序</option><option value="dps3">按 Lv3 DPS 降序</option><option value="dmg3">按 Lv3 伤害降序</option><option value="cost">按价格升序</option><option value="cd">按冷却升序</option></select>
        <input id="w-q" type="text" placeholder="搜索武器或进化名..." value="${esc(wQ)}" />
      </div>
      <div id="w-count" class="muted" style="margin-bottom:10px"></div>
      <div id="w-body" class="grid"></div>`;
    $('#w-syn').value = wSyn; $('#w-tag').value = wTag; $('#w-evo').value = wEvo; $('#w-sort').value = wSort;
    $('#w-syn').onchange = e => { wSyn = e.target.value; updateWeaponBody(); };
    $('#w-tag').onchange = e => { wTag = e.target.value; updateWeaponBody(); };
    $('#w-evo').onchange = e => { wEvo = e.target.value; updateWeaponBody(); };
    $('#w-sort').onchange = e => { wSort = e.target.value; updateWeaponBody(); };
    $('#w-q').oninput = e => { wQ = e.target.value.trim().toLowerCase(); updateWeaponBody(); };
    updateWeaponBody();
  }
  function updateWeaponBody() {
    let list = DATA.weapons.filter(w => {
      if (wSyn !== 'all' && String(w.synergy_id) !== wSyn) return false;
      if (wTag !== 'all' && !w.tags.some(t => t.en === wTag)) return false;
      if (wEvo === 'evo' && !w.evolution) return false;
      if (wEvo === 'starter' && !w.starter_for_hero) return false;
      if (wQ && !(w.name + ' ' + w.info + ' ' + (w.evolution ? w.evolution.evo_name : '')).toLowerCase().includes(wQ)) return false;
      return true;
    });
    const sorters = {
      id: (a,b) => a.id - b.id, cost: (a,b) => a.cost - b.cost,
      dmg3: (a,b) => b.damage[2] - a.damage[2],
      dps3: (a,b) => b.dps_lv3 - a.dps_lv3, cd: (a,b) => a.cooldown[2] - b.cooldown[2],
    };
    list.sort(sorters[wSort] || sorters.id);
    $('#w-count').textContent = `当前显示 ${list.length} / ${DATA.weapons.length} 把武器（${DATA.meta.damage_mode || '原始伤害（100%，无缩放）'}）`;
    $('#w-body').innerHTML = list.map(w => `<article class="card" id="weapon-${w.id}">
      <div class="card-head">
        <div><div class="card-title">${esc(w.name)}</div><div class="muted">${esc(w.synergy_name)} · 价格 ${w.cost} 玉米${w.starter_for_hero ? ' · 初始：' + esc(w.starter_for_hero) : ''}</div></div>
        <div class="pill-row">${w.unlock_cost > 0 ? `<span class="badge b-pink">${w.unlock_cost} 金羽毛</span>` : ''}<span class="badge b-gold">Lv3 DPS ${w.dps_lv3}</span></div>
      </div>
      <div class="pill-row">${w.tags.map(t => `<span class="badge b-cyan">${t.zh}</span>`).join('')}</div>
      <div style="font-size:13px">${esc(w.info)}</div>
      <div class="muted">伤害：<b>${w.damage.join('/')}</b></div>
      <div class="muted">DPS：${w.dps_lv1} / ${w.dps_lv2} / ${w.dps_lv3} ｜ 冷却：${w.cooldown.join('/')}s ｜ 射程：${w.range.join('/')}</div>
      ${w.evolution ? `<div style="font-size:12px;border-top:1px dashed var(--line);padding-top:6px"><span class="badge b-gold">进化</span> + <span class="link" onclick="codexJump('accessories','acc-${w.evolution.material_id}')">${esc(w.evolution.material_name)}</span> → <b>${esc(w.evolution.evo_name)}</b><div class="muted">${esc(w.evolution.evo_desc)}</div></div>` : ''}
    </article>`).join('');
  }

  // 4. ACCESSORIES
  let aSyn = 'all', aFilter = 'all', aSort = 'id', aQ = '';
  const STAT_LABELS = {max_hp:'HP',defense:'防御',dr_pct:'减伤%',power:'伤害%',haste:'攻速%',crit_rate:'暴击%',crit_mult:'暴伤%',range:'射程%',ranged_range:'远射%',area:'范围%',speed:'移速',cooldown:'冲刺CD',pickup:'拾取',income:'玉米%',price_up:'物价%',hurt:'受伤'};
  function renderAccessories() {
    const host = $('#tab-accessories');
    host.innerHTML = `<div class="controls">
        <select id="a-syn"><option value="all">全部羁绊</option>${DATA.synergies.map(s => `<option value="${s.id}">${esc(s.name)}</option>`).join('')}</select>
        <select id="a-filter"><option value="all">全部饰品 (102)</option><option value="tradeoff">权衡饰品 (34)</option><option value="unique">唯一饰品 (7)</option><option value="evo">进化材料</option></select>
        <select id="a-sort"><option value="id">默认排序</option><option value="cost">按价格升序</option></select>
        <input id="a-q" type="text" placeholder="搜索饰品..." value="${esc(aQ)}" />
      </div>
      <div id="a-count" class="muted" style="margin-bottom:10px"></div>
      <div id="a-body" class="grid"></div>`;
    $('#a-syn').value = aSyn; $('#a-filter').value = aFilter; $('#a-sort').value = aSort;
    $('#a-syn').onchange = e => { aSyn = e.target.value; updateAccessoryBody(); };
    $('#a-filter').onchange = e => { aFilter = e.target.value; updateAccessoryBody(); };
    $('#a-sort').onchange = e => { aSort = e.target.value; updateAccessoryBody(); };
    $('#a-q').oninput = e => { aQ = e.target.value.trim().toLowerCase(); updateAccessoryBody(); };
    updateAccessoryBody();
  }
  function updateAccessoryBody() {
    let list = DATA.accessories.filter(a => {
      if (aSyn !== 'all' && String(a.synergy_id) !== aSyn) return false;
      if (aFilter === 'tradeoff' && !a.is_tradeoff) return false;
      if (aFilter === 'unique' && !a.is_unique) return false;
      if (aFilter === 'evo' && !a.used_in_evolutions.length) return false;
      if (aQ && !(a.name + ' ' + a.info + ' ' + a.total_text).toLowerCase().includes(aQ)) return false;
      return true;
    });
    if (aSort === 'cost') list.sort((a,b) => a.cost - b.cost);
    else list.sort((a,b) => a.id - b.id);
    $('#a-count').textContent = `当前显示 ${list.length} / ${DATA.accessories.length} 件饰品`;
    $('#a-body').innerHTML = list.map(a => {
      const pills = Object.entries(a.stat_deltas).map(([k,v]) => `<span class="badge ${v > 0 ? 'b-green' : 'b-red'}">${STAT_LABELS[k]||k} ${v>0?'+':''}${v}</span>`).join('');
      const evoLinks = a.used_in_evolutions.map(u => `<span class="link" onclick="codexJump('weapons','weapon-${u.weapon_id}')">${esc(u.weapon_name)}→${esc(u.evo_name)}</span>`).join('、');
      return `<article class="card" id="acc-${a.id}">
        <div class="card-head">
          <div><div class="card-title">${esc(a.name)}</div><div class="muted">${esc(a.synergy_name)} · ${a.cost} 玉米</div></div>
          <div class="pill-row">${a.is_unique ? '<span class="badge b-blue">唯一</span>' : ''}${a.is_tradeoff ? '<span class="badge b-red">权衡</span>' : ''}</div>
        </div>
        <div style="font-size:13px">${esc(a.info)}</div>
        ${pills ? `<div class="pill-row">${pills}</div>` : ''}
        <div class="muted">${esc(a.total_text)}</div>
        ${evoLinks ? `<div class="muted">进化材料：${evoLinks}</div>` : ''}
      </article>`;
    }).join('');
  }

  // 5. RELICS, TALENTS, SUPPLIES
  let gSub = 'relics', tRar = 'all', tQ = '';
  function updateTalentBody() {
    const box = $('#t-body');
    if (!box) return;
    const list = DATA.talents.filter(t => (tRar === 'all' || String(t.rarity_id) === tRar) && (!tQ || (t.name + ' ' + t.desc).toLowerCase().includes(tQ)));
    const rarCls = ['','b-blue','b-purple'];
    box.innerHTML = `<div class="muted" style="margin-bottom:10px">当前显示 ${list.length} / ${DATA.talents.length} 项天赋</div>
      <div class="grid">${list.map(t => `<article class="card" id="talent-${t.id}">
        <div class="card-head"><span class="card-title">${esc(t.name)}</span><span class="badge ${rarCls[t.rarity_id]}">${esc(t.rarity)} · ${t.price}金</span></div>
        <div style="font-size:13px">${esc(t.desc)}</div>
        <div class="muted">最大等级：${t.max_rank}</div>
      </article>`).join('')}</div>
      <h2 class="section-title">保底天赋 (3)</h2>
      <div class="grid">${DATA.fallback_talents.map(ft => `<div class="card"><div class="card-title">${esc(ft.name)}</div><div class="muted">${esc(ft.desc)}</div></div>`).join('')}</div>`;
  }
  function renderGrowth() {
    const host = $('#tab-growth');
    let body = '';
    if (gSub === 'relics') {
      body = `<div class="grid">${DATA.relics.map(r => `<article class="card" id="relic-${r.id}">
        <div class="card-head"><span class="card-title" style="color:var(--gold)">${esc(r.name)}</span><span class="badge b-gold">圣物 #${r.id+1}</span></div>
        <div style="font-size:13px">${esc(r.desc)}</div>
      </article>`).join('')}</div>`;
    } else if (gSub === 'talents') {
      body = `<div class="controls">
          <select id="t-rar"><option value="all">全部稀有度 (86)</option><option value="0">普通</option><option value="1">稀有</option><option value="2">史诗</option></select>
          <input id="t-q" type="text" placeholder="搜索天赋..." value="${esc(tQ)}" />
        </div>
        <div id="t-body"></div>`;
    } else {
      const cg = DATA.consumables_and_growth;
      body = `<h2 class="section-title">3 种稀有补给（每秒 ${(cg.rare_supplies[0].drop_chance*100).toFixed(0)}% 概率掉落）</h2>
        <div class="grid">${cg.rare_supplies.map(s => `<div class="card"><div class="card-head"><span class="card-title">${esc(s.name)}</span><span class="badge b-cyan">权重 ${esc(s.weight)}</span></div><div class="muted">${esc(s.effect)}</div></div>`).join('')}</div>
        <h2 class="section-title">专属演出机制</h2><div class="card"><div style="font-size:13px">${esc(cg.stage_act_formula)}</div></div>
        <h2 class="section-title">8 种升级通用属性</h2><div class="table-wrap"><table><thead><tr><th>属性</th><th>每级成长</th><th>上限</th></tr></thead><tbody>${cg.growth_stats.map(st => `<tr><td><b>${esc(st.name)}</b></td><td>+${st.per_level}${st.unit}</td><td>${esc(st.cap)}</td></tr>`).join('')}</tbody></table></div>`;
    }
    host.innerHTML = `<div class="sub-tabs">
        <button class="sub-btn ${gSub==='relics'?'active':''}" data-g="relics">Boss 圣物 (18)</button>
        <button class="sub-btn ${gSub==='talents'?'active':''}" data-g="talents">天赋与保底 (86+3)</button>
        <button class="sub-btn ${gSub==='supplies'?'active':''}" data-g="supplies">补给与升级属性</button>
      </div>${body}`;
    $$('.sub-btn', host).forEach(b => b.onclick = () => { gSub = b.dataset.g; renderGrowth(); });
    if ($('#t-rar')) { $('#t-rar').value = tRar; $('#t-rar').onchange = e => { tRar = e.target.value; updateTalentBody(); }; }
    if ($('#t-q')) { $('#t-q').oninput = e => { tQ = e.target.value.trim().toLowerCase(); updateTalentBody(); }; }
    if (gSub === 'talents') updateTalentBody();
  }

  // 6. SYNERGIES & SYSTEMS
  let openSyn = 1;
  function renderSystems() {
    const host = $('#tab-systems');
    const synCards = DATA.synergies.map(s => {
      const ws = s.weapon_ids.map(id => DATA.weapons.find(x => x.id === id)).filter(Boolean);
      const as = s.accessory_ids.map(id => DATA.accessories.find(x => x.id === id)).filter(Boolean);
      return `<article class="card">
        <div class="card-head" style="cursor:pointer" data-syn-toggle="${s.id}">
          <span class="card-title" style="color:var(--gold)">${esc(s.name)}</span>
          <span class="badge b-cyan">${ws.length} 武器 / ${as.length} 饰品</span>
        </div>
        <div style="font-size:13px"><b>2 件：</b>${esc(s.tier2)}</div>
        <div style="font-size:13px"><b>4 件：</b>${esc(s.tier4)}</div>
        <div style="font-size:13px"><b>6 件：</b>${esc(s.tier6)}</div>
        <div class="muted">${esc(s.mechanic_notes)}</div>
        ${openSyn === s.id ? `<div style="border-top:1px dashed var(--line);padding-top:8px;font-size:12px">
          <div><b>武器：</b>${ws.map(w => `<span class="link" onclick="codexJump('weapons','weapon-${w.id}')">${esc(w.name)}</span>`).join('、')}</div>
          <div style="margin-top:4px"><b>饰品：</b>${as.map(a => `<span class="link" onclick="codexJump('accessories','acc-${a.id}')">${esc(a.name)}</span>`).join('、')}</div>
        </div>` : `<div class="muted" style="cursor:pointer" data-syn-toggle="${s.id}">点击展开全部武器与饰品清单 ▾</div>`}
      </article>`;
    }).join('');
    const h = DATA.hype_system;
    const hypeRows = h.tiers.map(t => `<tr><td>${t.tier} 档</td><td><b>${esc(t.name)}</b></td><td>${esc(t.range)}</td><td>+${t.damage_bonus_pct}%</td><td>+${t.haste_bonus_pct}%</td><td>+${t.crit_bonus_pct}%</td><td>+${t.corn_bonus_pct}%</td><td>×${t.elite_mult}</td><td>×${t.enemy_speed_mult}</td></tr>`).join('');
    const evRows = DATA.events.map(e => `<tr id="event-${e.id}"><td><b>${esc(e.name)}</b></td><td>${esc(e.desc)}</td><td>${e.duration}s</td><td>${esc(e.trigger)}</td></tr>`).join('');
    const bRows = DATA.bounties.map(b => `<tr><td><b>${esc(b.name)}</b></td><td>${esc(b.goal)}</td><td>${esc(b.reward)}</td></tr>`).join('');
    const m = DATA.meta;
    host.innerHTML = `<h2 class="section-title">5 大主题羁绊（点击展开成员）</h2><div class="grid">${synCards}</div>
      <h2 class="section-title">黑红铁三角（热度、聚光灯、顶流觉醒与摆 Pose）</h2>
      <div class="muted" style="margin-bottom:8px">聚光灯每秒出现概率 ${((h.spot_chance_per_sec ?? 0.001)*100).toFixed(1)}% · 走出范围即消失重算 · 仅灯内压暗四周 · 半径 ${h.spot_radius}px · 灯内 +${h.spot_heat_per_sec} 热度/s · 压力倍率 ×${h.spot_pressure} · 占领 C 位 ${h.capture_time}s (+${h.capture_heat} 热度)</div>
      <div class="muted" style="margin-bottom:8px"><b>顶流觉醒：</b>满 100 热度触发 10s，伤害 +25%、攻速 +30%，结束清弹撒 6 玉米并回落至 60 热度 ｜ <b>摆 Pose：</b>12s CD、0.7s 无敌、185px 清弹击退、灯内 3s 必暴</div>
      <div class="table-wrap"><table><thead><tr><th>档位</th><th>名称</th><th>热度范围</th><th>伤害</th><th>攻速</th><th>暴击</th><th>玉米收益</th><th>精英率</th><th>敌移速</th></tr></thead><tbody>${hypeRows}</tbody></table></div>
      <h2 class="section-title">出道考核 0–5 级难度倍率表</h2>
      <div class="table-wrap"><table><thead><tr><th>危险等级</th><th>敌 HP 倍率</th><th>敌 ATK 倍率</th><th>敌 DEF 加成</th><th>敌移速倍率</th><th>金羽毛结算倍率</th></tr></thead><tbody>${m.danger_levels.map(d => `<tr><td><b>危险 ${d.danger}</b></td><td>×${d.enemy_hp_mult}</td><td>×${d.enemy_atk_mult}</td><td>+${d.enemy_def_add}</td><td>×${d.enemy_speed_mult}</td><td>×${d.feather_mult}</td></tr>`).join('')}</tbody></table></div>
      <h2 class="section-title">核心战斗公式速查</h2>
      <div class="table-wrap"><table><tbody>
        <tr><td><b>武器伤害结算</b></td><td>${esc(m.damage_mode || '原始伤害（100%，无缩放）')}（初始全局伤害 ${m.base_global_damage_pct}%）</td></tr>
        <tr><td><b>防御减伤公式</b></td><td>受伤倍率 <code>${esc(m.defense_formula)}</code>，暴击额外 <b>${m.crit_armor_pen_pct}% 穿甲</b></td></tr>
        <tr><td><b>玉米折算与槽位</b></td><td>掉落按 <b>${esc(m.corn_payout_ratio)}</b> 折算 ｜ 武器槽 ${m.weapon_slots}（圣物可 +1 至 ${m.weapon_slots_max}）｜ 饰品无限槽</td></tr>
        <tr><td><b>合成与升阶</b></td><td>${esc(m.merge_rule)} 升阶价：${m.upgrade_prices.join(' / ')} 玉米</td></tr>
      </tbody></table></div>
      <h2 class="section-title">24 种随机事件</h2>
      <div class="table-wrap"><table><thead><tr><th>事件</th><th>效果</th><th>时长</th><th>触发方式</th></tr></thead><tbody>${evRows}</tbody></table></div>
      <h2 class="section-title">6 种舞台悬赏令</h2>
      <div class="table-wrap"><table><thead><tr><th>悬赏</th><th>目标</th><th>奖励</th></tr></thead><tbody>${bRows}</tbody></table></div>`;
    $$('[data-syn-toggle]', host).forEach(el => el.onclick = () => {
      const id = +el.dataset.synToggle;
      openSyn = (openSyn === id) ? -1 : id;
      renderSystems();
    });
  }

  renderHeroes();
  renderEnemies();
  renderWeapons();
  renderAccessories();
  renderGrowth();
  renderSystems();
})();
</script>
</body>
</html>
"""


def main():
    data = json.loads(DATA_PATH.read_text(encoding="utf-8"))
    meta = data["meta"]
    raw_json = json.dumps(data, ensure_ascii=False, separators=(",", ":"))
    raw_json = raw_json.replace("</script>", "<\\/script>")
    icon_uri = ""
    if ICON_PATH.exists():
        icon_uri = "data:image/png;base64," + base64.b64encode(ICON_PATH.read_bytes()).decode("ascii")
    html = (
        HTML_TEMPLATE
        .replace("__GAME_NAME__", meta["game_name"])
        .replace("__VERSION__", meta["version"])
        .replace("__ICON_DATA_URI__", icon_uri)
        .replace("__JSON_DATA__", raw_json)
    )
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUT_PATH.write_text(html, encoding="utf-8")
    print(f"Built {OUT_PATH} ({len(html)} bytes)")


if __name__ == "__main__":
    main()
