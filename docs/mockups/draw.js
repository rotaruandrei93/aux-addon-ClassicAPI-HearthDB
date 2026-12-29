// Draws the README mockups. The geometry and colours follow the addon's own code (frame.lua, gui/core.lua,
// tabs/*/frame.lua); icons, items, sellers and prices are made up.
// Usage: npm i playwright @fontsource/archivo-narrow @fontsource/pt-sans-narrow @fontsource/cinzel
//        node docs/mockups/draw.js            (ffmpeg is needed for the animation)
const fs = require('fs'), os = require('os'), path = require('path')
const { execFileSync } = require('child_process')
const { chromium } = require('playwright')
const OUT = path.join(__dirname, '..', 'images')
const MODULES = process.env.FONT_MODULES || path.join(process.cwd(), 'node_modules')

const font = (family, pkg, weight) => {
  const file = path.join(MODULES, '@fontsource', pkg, 'files', `${pkg}-latin-${weight}-normal.woff2`)
  return `@font-face{font-family:'${family}';font-weight:${weight};src:url(data:font/woff2;base64,${fs.readFileSync(file).toString('base64')})}`
}
const FONTS = [font('Archivo Narrow', 'archivo-narrow', 400), font('Archivo Narrow', 'archivo-narrow', 600),
  font('PT Sans Narrow', 'pt-sans-narrow', 400), font('PT Sans Narrow', 'pt-sans-narrow', 700),
  font('Cinzel', 'cinzel', 700)].join('')

// ---------- data
const Q = { common: '#fff', uncommon: '#1eff00', rare: '#0070dd' }
const ITEMS = { // name: [quality, icon, historical unit value in copper, level]
  'Black Lotus': ['uncommon', 'flower', 420000, 1], 'Arcanite Bar': ['uncommon', 'bar', 182000, 1],
  'Mooncloth': ['uncommon', 'cloth', 96000, 1], 'Felcloth': ['common', 'felcloth', 31000, 1],
  'Righteous Orb': ['uncommon', 'orb', 148000, 1], 'Large Brilliant Shard': ['rare', 'shard', 54000, 1],
  'Essence of Fire': ['uncommon', 'fire', 88000, 1], 'Dreamfoil': ['common', 'herb', 6200, 1],
  'Runecloth': ['common', 'rune', 1150, 1], 'Thorium Bar': ['common', 'thorium', 5400, 1],
  'Mountain Silversage': ['common', 'sage', 7800, 1], 'Living Essence': ['uncommon', 'life', 41000, 1],
  'Dark Rune': ['common', 'darkrune', 13500, 1], 'Thick Leather': ['common', 'leather', 600, 1], 'Rugged Leather': ['common', 'leather', 900, 1],
  'Elixir of the Mongoose': ['common', 'potion', 24000, 46],
}
const GLYPH = {
  flower: ['#241432', '<g fill="#7b4fc9"><ellipse cx="16" cy="9" rx="4" ry="7"/><ellipse cx="9" cy="17" rx="7" ry="4"/><ellipse cx="23" cy="17" rx="7" ry="4"/><ellipse cx="12" cy="23" rx="4" ry="6"/><ellipse cx="20" cy="23" rx="4" ry="6"/></g><circle cx="16" cy="17" r="4" fill="#f3d76b"/>'],
  bar: ['#10243a', '<path d="M4 21l6-10h16l3 5-6 9H7z" fill="#5fa8d8"/><path d="M10 11h16l3 5H13z" fill="#bfe6ff"/>'],
  thorium: ['#152b22', '<path d="M4 21l6-10h16l3 5-6 9H7z" fill="#4f8f74"/><path d="M10 11h16l3 5H13z" fill="#a9dcc4"/>'],
  cloth: ['#1a1f45', '<path d="M5 8l22-3v20L5 28z" fill="#7f8fe8"/><path d="M5 8l22-3v6L5 14z" fill="#d4dcff"/>'],
  felcloth: ['#0f2a12', '<path d="M5 8l22-3v20L5 28z" fill="#3f8f3a"/><path d="M5 8l22-3v6L5 14z" fill="#9be06a"/>'],
  rune: ['#2d2119', '<path d="M5 8l22-3v20L5 28z" fill="#a08562"/><path d="M5 8l22-3v6L5 14z" fill="#e4cfa9"/><path d="M12 15v9M12 17l6 3" stroke="#5b3d22" stroke-width="2"/>'],
  leather: ['#2a170c', '<path d="M8 4l5 4h6l5-4 3 8-4 5 3 9-8 2-2-3-2 3-8-2 3-9-4-5z" fill="#99592d"/>'],
  orb: ['#33290c', '<circle cx="16" cy="16" r="10" fill="#d9a520"/><circle cx="13" cy="12" r="4" fill="#fff3b8"/>'],
  shard: ['#0c2340', '<path d="M15 3l8 10-6 16L8 17z" fill="#3d8ff0"/><path d="M15 3l2 26L8 17z" fill="#b6dcff"/>'],
  fire: ['#3a1206', '<path d="M16 3c2 6 9 8 8 16a8 8 0 0 1-16 0c0-4 3-5 4-9 2 2 3 3 3 5 2-3 2-8 1-12z" fill="#ff7a1a"/><path d="M16 16c1 3 4 4 3 8a3.500 3.500 0 0 1-7 0c0-3 3-4 4-8z" fill="#ffe27a"/>'],
  life: ['#0c3312', '<circle cx="16" cy="17" r="9" fill="#3fc24d"/><path d="M16 6v20M16 15l6-5M16 20l-6-5" stroke="#d3ffd0" stroke-width="2"/>'],
  herb: ['#15280f', '<path d="M16 29C15 18 8 14 5 6c8 1 11 6 11 11 0-6 4-11 11-12-2 9-10 12-11 24z" fill="#6cae4a"/><circle cx="16" cy="9" r="3" fill="#d58cf0"/>'],
  sage: ['#1e2a30', '<path d="M16 29C15 18 8 14 5 6c8 1 11 6 11 11 0-6 4-11 11-12-2 9-10 12-11 24z" fill="#a9c6cf"/>'],
  darkrune: ['#200d2b', '<rect x="7" y="4" width="18" height="24" rx="5" fill="#53405f"/><path d="M12 9l8 7-8 7M20 9v14" stroke="#d267ff" stroke-width="2.500" fill="none"/>'],
  potion: ['#2b1c08', '<path d="M13 4h6v7l6 12a4 4 0 0 1-4 6H11a4 4 0 0 1-4-6l6-12z" fill="#cfd8dc"/><path d="M10 19h12l3 5a3 3 0 0 1-3 4H10a3 3 0 0 1-3-4z" fill="#f08a24"/>'],
}
const icon = (name, size) => {
  const [bg, body] = GLYPH[ITEMS[name][1]]
  return `<svg class="icon" width="${size}" height="${size}" viewBox="0 0 32 32"><rect width="32" height="32" fill="${bg}"/>${body}<rect x=".5" y=".5" width="31" height="31" fill="none" stroke="#000" /></svg>`
}
const gsc = c => [Math.floor(c / 10000), Math.floor(c % 10000 / 100), c % 100]
const G = '<i style="color:#ffd70a">g</i>', S = '<i style="color:#c7c7cf">s</i>', C = '<i style="color:#eda55f">c</i>'
const two = n => String(n).padStart(2, '0')
const money = c => { const [g, s, k] = gsc(Math.round(c)); return g ? `${g}${G} ${two(s)}${S} ${two(k)}${C}` : s ? `${s}${S} ${two(k)}${C}` : `${k}${C}` }
const short = c => { const [g, s, k] = gsc(Math.round(c)); return [g && g + G, s && s + S, k && k + C].filter(Boolean).join(' ') }
const pctColor = p => p < 50 ? '#2992ff' : p < 80 ? '#16ff16' : p < 110 ? '#ff0' : p < 135 ? '#ff9218' : '#f00'
const pct = p => `<span style="color:${pctColor(p)}">${p}%</span>`
const TIME = { 1: ['30m', '#f00'], 2: ['2h', '#ff9218'], 3: ['8h', '#ff0'], 4: ['72h', '#2992ff'] }
const time = t => `<span style="color:${TIME[t][1]}">${TIME[t][0]}</span>`

// name, auctions, stack, time, seller, percent of historical value, [indented, expandable]
const RESULTS = [
  ['Felcloth', 1, 5, 3, 'Threadbare', 41], ['Dark Rune', 1, 10, 2, 'Grimtotem', 48],
  ['Arcanite Bar', 3, 1, 4, 'Smeltdown', 57, 0, 1], ['Mooncloth', 2, 1, 4, 'Lunaweave', 61, 0, 1],
  ['Living Essence', 1, 4, 3, 'Barkskin', 63], ['Black Lotus', 1, 1, 1, 'Herbalife', 66],
  ['Essence of Fire', 4, 2, 4, 'Emberkin', 68, 0, 1], ['Dreamfoil', 6, 20, 4, 'Petalbrook', 69, 0, 1],
  ['Runecloth', 12, 20, 4, 'Threadbare', 71, 0, 1], ['Large Brilliant Shard', 2, 5, 3, 'Dustbound', 72, 0, 1],
  ['Righteous Orb', 1, 1, 2, 'Stratrunner', 74], ['Thorium Bar', 5, 20, 4, 'Smeltdown', 75, 0, 1],
  ['Mountain Silversage', 3, 20, 3, 'Petalbrook', 77, 0, 1], ['Rugged Leather', 8, 20, 4, 'Hidehunter', 78, 0, 1],
  ['Thick Leather', 7, 20, 4, 'Hidehunter', 79, 0, 1],
]
const COLS = [['Item', 35, 'left'], ['Lvl', 3.5], ['Auctions', 6], ['Stack<br>Size', 5.5], ['Time<br>Left', 4], ['Seller', 13],
  ['Auction Bid<br>(per item)', 12.5, 'right'], ['Auction Buyout<br>(per item)', 12.5, 'right'], ['% Hist.<br>Value', 8]]

// ---------- widgets
const box = (cls, x, y, w, h, html = '', style = '') => `<div class="${cls}" style="left:${x}px;top:${y}px;width:${w}px;height:${h}px;${style}">${html}</div>`
const btn = (x, y, w, h, text, o = {}) => box('btn' + (o.off ? ' off' : '') + (o.on ? ' on' : '') + (o.small ? ' small' : ''), x, y, w, h, `<b>${text}</b>`)
const input = (x, y, w, h, html, style = '') => box('input', x, y, w, h, `<span>${html}</span>`, style)
const label = (x, y, html, style = '') => `<div class="label" style="left:${x}px;top:${y}px;${style}">${html}</div>`

const table = (y, h, rows, n, selected = -1) => {
  const bar = 18, w = 760 - bar, rh = (h - 29) / n
  const cells = (list, cls) => list.map((c, i) => `<div class="${cls}" style="width:${COLS[i][1]}%;text-align:${COLS[i][2] || 'center'}">${c}</div>`).join('')
  let html = `<div class="head">${cells(COLS.map(c => c[0]), 'hc')}</div>`
  rows.forEach((r, i) => {
    const [name, count, stack, t, seller, p, indent, expand, units] = r
    const [q, , value, lvl] = ITEMS[name], buy = Math.ceil(value * p / 100)
    const item = `<span style="padding-left:${indent ? 11 : 1}px;opacity:${indent ? .7 : 1}">${icon(name, rh - 4)}</span><span style="color:${Q[q]};opacity:${indent ? .7 : 1}">${name}</span>`
    const cols = units ? [item + `&nbsp;(${units} units)`, lvl, `<span style="color:#9ff">${count}</span>`, '', '', '', '', '', '']
      : [item, lvl, expand ? `<span style="color:#9ff">${count}</span>` : count, stack, time(t), seller, money(buy * .9), money(buy), pct(p)]
    html += `<div class="row${i % 2 ? ' alt' : ''}${i === selected ? ' sel' : ''}" style="height:${rh}px;line-height:${rh}px">${cells(cols, 'c')}</div>`
  })
  return box('table', 4, y, w, h, html) + box('scroll', 4 + w + 3, y + 4, 12, h - 8, '<u></u><s></s><u class="dn"></u>')
}

const WIDTH = { Search: 66, Post: 53, Auctions: 80, Bids: 53 }
const chrome = (theme, tab, status, footer, inner) => {
  let x = 4
  const tabs = Object.keys(WIDTH).map(t => { const h = box('tab' + (t === tab ? ' on' : ''), x, 0, WIDTH[t], 27, `<b>${t}</b>`); x += WIDTH[t] + (theme === 'pfui' ? 5 : 2); return h }).join('')
  const g = theme === 'pfui' ? 5 : 5
  let fx = 4 + 210 + g
  const feet = footer.map(([t, w, o]) => { const h = btn(fx, 417, w, 25, t, o); fx += w + g; return h }).join('')
  const prog = status.fill === undefined ? '' : `<div class="fill" style="width:${status.fill * 100}%;opacity:${status.alpha ?? 1}"><em></em></div>`
  const sweep = status.sweep === undefined ? '' : `<div class="sweep" style="left:${status.sweep}px"></div>`
  return `<div class="aux ${theme}"><div class="tabs">${tabs}</div><div class="win"></div>${inner}` +
    box('status', 4, 417, 210, 25, `<div class="clip">${prog}${sweep}</div><b>${status.text}</b>`) + feet +
    label(484, 421, money(12847362), `width:126px;text-align:right`) +
    btn(theme === 'modern' ? 638 : 618, 417, theme === 'modern' ? 60 : 80, 25, '<span style="color:#00b4ff">Blizzard UI</span>', { small: 1 }) + btn(703, 417, 60, 25, 'Close') + '</div>'
}
const searchTop = (sub, query) => btn(5, 8, 30, 25, '◀') + btn(39, 8, 30, 25, '▶', { off: 1 }) + btn(73, 8, 60, 25, 'Range:', { small: 1 }) +
  input(141, 8, 40, 25, '1', 'text-align:center') + label(183, 12, '-') + input(192, 8, 40, 25, '', '') + input(240, 8, 435, 25, query) + btn(683, 8, 80, 25, 'Search') +
  box('line', 2, 40, 764, 2) + ['Search Results', 'Saved Searches', 'Filter Builder'].map((t, i) => btn(14 + 175 * i, 49, 170, 22, t, { on: i === sub })).join('') + box('check', 542, 52, 16, 16) + label(563, 51, 'Vendor deals, min:') + input(665, 49, 72, 22, '5' + S, 'text-align:center')
const QUERY = '<span style="color:#ff9218">Trade Goods</span>/<span style="color:#ff9218">percent</span>/80'

const search = (theme, o = {}) => {
  const rows = o.rows || RESULTS
  return chrome(theme, 'Search', o.status || { text: 'Scan complete' }, [['Bid', 80, { off: o.selected === undefined }], ['Buyout', 80, { off: o.selected === undefined }], ['Clear', 80]],
    searchTop(0, o.query || QUERY) + box('panel', 4, 80, 760, 332) + btn(664, 82, 96, 20, o.grouped ? 'Grouped: On' : 'Grouped: Off') + table(104, 306, rows, 15, o.selected))
}

const post = theme => {
  const inv = [['Arcanite Bar', 6], ['Dark Rune', 24], ['Dreamfoil', 60], ['Elixir of the Mongoose', 15], ['Felcloth', 35], ['Living Essence', 8], ['Runecloth', 180]]
  const rows = [[1, 4, 5, 86], [3, 4, 5, 88], [2, 3, 5, 91], [1, 2, 10, 94], [4, 4, 5, 97], [2, 4, 1, 104], [1, 3, 5, 112], [1, 4, 5, 138]]
  const px = 220, pw = 544, value = ITEMS.Felcloth[2], mine = Math.floor(value * .86 * .95)
  const slider = (y, text, v, f) => label(px + 13, y - 17, text) + box('track', px + 13, y + 3, 190, 8, `<s style="left:${f}%"></s>`) + input(px + 208, y - 2, 45, 18, v, 'text-align:center')
  const list = `<div class="head">${['Auctions', 'Time Left', 'Stack Size', 'Auction Buyout (per item)', '% Hist. Value'].map((t, i) => `<div class="hc one" style="width:${[15, 15, 15, 40, 15][i]}%;text-align:${i === 3 ? 'right' : 'center'}">${t}</div>`).join('')}</div>` +
    rows.map((r, i) => `<div class="row${i % 2 ? ' alt' : ''}${i === 0 ? ' sel' : ''}" style="height:18px;line-height:18px">${[r[0], time(r[1]), r[2] === 5 ? '<span style="color:#16ff16">5</span>' : r[2], money(value * r[3] / 100), pct(r[3])].map((c, j) => `<div class="c" style="width:${[15, 15, 15, 40, 15][j]}%;text-align:${j === 3 ? 'right' : 'center'}">${c}</div>`).join('')}</div>`).join('')
  return chrome(theme, 'Post', { text: 'Scan complete' }, [['Post', 80], ['Refresh', 80]],
    box('panel', 4, 8, 212, 404) + box('check', 53, 23, 16, 16) + label(74, 23, 'Show hidden items') + box('line', 6, 53, 208, 2) +
    inv.map(([n, c], i) => box('inv' + (n === 'Felcloth' ? ' sel' : ''), 6, 60 + i * 44, 190, 42, icon(n, 34) + `<q>${c}</q><span style="color:${Q[ITEMS[n][0]]}">[${n}]</span>`)).join('') +
    box('scroll', 200, 62, 12, 346, '<u></u><s></s><u class="dn"></u>') +
    box('panel', px, 8, pw, 191) + box('inv', px + 10, 14, 250, 40, icon('Felcloth', 36) + '<q>35</q><span>[Felcloth]</span>') +
    slider(82, 'Stack Size', 5, 24) + slider(124, 'Stack Count', 7, 92) + label(px + 13, 144, 'Duration') + input(px + 13, 159, 100, 20, '24 Hours') +
    box('check', px + 440, 14, 16, 16) + label(px + 461, 14, 'Hide this item') +
    label(px + 291, 51, 'Unit Starting Price') + input(px + 293, 68, 124, 22, money(ITEMS.Felcloth[2] * .86 * .9), 'text-align:right') + label(px + 484, 71, pct(77)) +
    label(px + 291, 93, 'Unit Buyout Price') + input(px + 293, 110, 124, 22, money(mine), 'text-align:right') + label(px + 484, 113, pct(82)) +
    label(px + 423, 51, 'Undercut') + input(px + 425, 68, 48, 22, '10%', 'text-align:center') + label(px + 423, 93, 'Undercut') + input(px + 425, 110, 48, 22, '5%', 'text-align:center') +
    label(px + 293, 146, 'Unit Vendor Price: ' + short(500)) +
    label(px + 8, 181, `Per stack: AH ${short(mine * 5)} | Vendor ${short(2500)} | Difference ${short(mine * 5 - 2500)} before fees`, 'font-size:12.5px') +
    box('panel', px, 203, pw, 209) + box('table', px + 2, 205, pw - 22, 204, list) + box('scroll', px + pw - 16, 209, 12, 196, '<u></u><s></s><u class="dn"></u>'))
}

const tooltip = () => {
  const [g, s, c] = ['#ffd94a,#b57f0c', '#f2f2f2,#8b8b95', '#e59a62,#87451c'].map(k => `<i class="coin" style="background:radial-gradient(circle at 35% 30%,${k})"></i>`)
  const coins = v => { const [a, b, d] = gsc(v); return (a ? `${a}${g} ` : '') + `${a ? two(b) : b}${s} ${two(d)}${c}` }
  const v = ITEMS.Felcloth[2]
  return `<div class="tip"><div style="font-size:19px">Felcloth</div><div style="margin-top:8px;color:#cc7f19">Vendor: <b>${coins(500)}</b></div><div style="color:#ffff9a">Auction: <b>${coins(v)}</b></div><div style="color:#ffff9a">Today: <b>${coins(Math.ceil(v * .41))}</b> (${pct(41)})</div></div>`
}
const summary = () => {
  const rows = [['Black Lotus', 1, 277200], ['Arcanite Bar', 3, 311220], ['Dark Rune', 10, 64800], ['Felcloth', 5, 63550]]
  return `<div class="aux pfui sum"><div class="panel" style="inset:0"></div>` + label(10, 8, 'Purchase Summary') + label(208, 8, short(rows.reduce((t, r) => t + r[2], 0)), 'width:84px;text-align:right') +
    label(10, 28, 'Item', 'opacity:.75') + label(160, 28, 'Count', 'width:40px;text-align:right;opacity:.75') + label(208, 28, 'Gold Spent', 'width:84px;text-align:right;opacity:.75') +
    rows.map((r, i) => label(10, 50 + i * 19, r[0]) + label(160, 50 + i * 19, r[1] + 'x', 'width:40px;text-align:right') + label(208, 50 + i * 19, short(r[2]), 'width:84px;text-align:right')).join('') + '</div>'
}

// ---------- styles
const CSS = `${FONTS}
*{box-sizing:border-box;margin:0} i{font-style:normal} body{background:transparent}
.aux{position:relative;width:768px;height:476px;font:15px/18px 'Archivo Narrow';color:#fffefa} .aux>div,.tabs>div{position:absolute;white-space:nowrap}
.win{inset:0 0 29px;z-index:0} .aux>div{z-index:1} .aux>.win{z-index:0} .aux>.tabs{z-index:0;top:446px;left:0} .aux>.panel{z-index:0}
.btn,.tab,.status{display:flex;align-items:center;justify-content:center;font-size:18px} .btn b,.tab b,.status b{font-weight:400;position:relative} .btn.small{font-size:13px} .label{color:#d8e1d3;font-size:14px}
.input{padding:0 6px;overflow:hidden;display:flex;align-items:center;white-space:pre} .input[style*=right]{justify-content:flex-end} .input[style*=center]{justify-content:center} .head{display:flex;height:27px;margin-bottom:2px} .hc{height:27px;font-size:12px;line-height:12.500px;display:flex;flex-direction:column;justify-content:center;padding:0 3px;border-right:1px solid #0008} .hc[style*=center]{align-items:center}.hc[style*=right]{align-items:flex-end}
.row{display:flex;font-size:14px} .c{overflow:hidden;padding:0 3px} .c .icon{vertical-align:middle;margin:-2px 4px 0 0} .c span{display:inline-block}
.status{overflow:hidden} .clip{position:absolute;inset:3px;overflow:hidden} .fill{position:absolute;inset:0 auto 0 0;background:linear-gradient(#ffd10029,#ffd1006b)} .fill em{position:absolute;right:0;top:0;bottom:0;width:2px;background:#ffed73} .fill em:before{content:'';position:absolute;right:2px;top:0;bottom:0;width:16px;background:linear-gradient(90deg,#ffd10000,#ffd10061)}
.sweep{position:absolute;top:0;bottom:0;width:72px;background:linear-gradient(90deg,#ffd10000,#ffd1004d,#ffd10000)}
.scroll{border-radius:2px} .scroll s{position:absolute;left:1px;right:1px;top:16px;height:60px} .scroll u{position:absolute;left:0;right:0;top:0;height:12px;text-decoration:none} .scroll u.dn{top:auto;bottom:0} .scroll u:after{content:'▲';position:absolute;inset:0;font:8px/12px sans-serif;text-align:center;color:#ffd100} .scroll u.dn:after{content:'▼'}
.inv{display:flex;align-items:center;gap:8px;padding-left:4px;font-size:15px} .inv q{quotes:none;position:absolute;left:4px;width:33px;text-align:right;bottom:4px;font:600 13px/13px 'Archivo Narrow';text-shadow:1px 1px 0 #000,-1px 0 0 #000,0 -1px 0 #000}
.track s{position:absolute;top:-4px;width:9px;height:16px}
/* blizzard */
.blizzard .win{inset:-10px -10px 19px;background:#181818fa;border:3px solid #8d8d8d;border-radius:9px;box-shadow:inset 0 0 0 1px #333,0 0 0 1px #000}
.blizzard .panel{background:#0b0b18;border:2px solid #777;border-radius:5px} .blizzard .line{background:linear-gradient(#777,#222)}
.blizzard .btn{background:linear-gradient(#a01c12,#7a0b05 45%,#560502);border:1px solid #000;border-radius:4px;box-shadow:inset 0 0 0 1px #c8804d88,inset 0 1px 0 1px #ffb08044;color:#ffd100;font-size:14px;text-shadow:1px 1px #000} .blizzard .btn.off{background:linear-gradient(#555,#333);color:#888;box-shadow:inset 0 0 0 1px #777} .blizzard .btn.on{background:linear-gradient(#d2452f,#a01c12 45%,#7a0b05);color:#fff}
.blizzard .input{background:#000c;border:1px solid #6d6d6d;border-radius:4px} .blizzard .hc{background:linear-gradient(#5d5a4a,#2f2c22);color:#fff} .blizzard .row.alt{background:#ffffff0a} .blizzard .sel{background:linear-gradient(90deg,#ffd10000,#ffd10066 20%,#ffd10066 80%,#ffd10000)!important}
.blizzard .status{background:#000;border:3px solid #7e7a70;border-radius:5px;font-size:15px} .blizzard .clip:before{content:'';position:absolute;inset:0;background:linear-gradient(#8aa3d8,#2a4a95 45%,#132a66)}
.blizzard .tabs{top:463px} .blizzard .tab{background:linear-gradient(#1c1c1c,#3a3732);border:2px solid #7c7c7c;border-top:0;border-radius:0 0 7px 7px;color:#ffd100;font-size:14px;height:25px!important} .blizzard .tab.on{color:#fff;background:linear-gradient(#181818,#55504a)}
.blizzard .scroll{background:#0006} .blizzard .scroll s,.blizzard .track s{background:linear-gradient(90deg,#999,#555);border:1px solid #000;border-radius:3px} .blizzard .track{background:#111;border:1px solid #888;border-radius:4px} .blizzard .check{background:#111;border:2px solid #998a5c;border-radius:3px}
/* modern */
.modern .win{background:#181818fa;border:1.500px solid #1e1e1e;box-shadow:0 0 0 1px #000} .modern .panel{background:#181818;border:1.500px solid #ffffff14} .modern .line{background:#ffffff14}
.modern .btn,.modern .input,.modern .status{background:#2a2a2a} .modern .btn.off{color:#93978b} .modern .btn.on{background:#464646} .modern .input{font-size:15px}
.modern .hc{background:#ffffff17;color:#d8e1d3} .modern .row.alt{background:#ffffff08} .modern .sel{background:#ffe60066!important} .modern .clip{inset:0;background:#303855}
.modern .tab{background:#2a2a2a} .modern .tab.on{background:#181818;height:31px!important;color:#d8e1d3} .modern .scroll{background:#ffffff08} .modern .scroll u{display:none} .modern .scroll s{top:0;background:#3c3c3c} .modern .track{background:#2a2a2a;height:6px!important} .modern .track s{background:#d8e1d3;width:7px} .modern .check{background:#2a2a2a}
/* pfui */
.pfui{font-family:'PT Sans Narrow'} .pfui .win{inset:0 0 28px;background:#000000d4;border:2px solid #2d2a27;border-radius:6px;box-shadow:0 0 8px 2px #000b} .pfui .panel{background:#0000008c;border:2px solid #333;border-radius:5px} .pfui .line{background:#333}
.pfui .btn,.pfui .tab,.pfui .input,.pfui .status{background:#000;border:2px solid #333;border-radius:5px} .pfui .btn,.pfui .tab{color:#ffd100;font-size:14px;text-shadow:1px 1px #000} .pfui .btn b,.pfui .tab b,.pfui .status b{font-weight:700} .pfui .btn.off{color:#808080} .pfui .btn.on{color:#fff;border-color:#c79c6e} .pfui .input{font-size:14px}
.pfui .tabs{top:449px} .pfui .tab{height:25px!important} .pfui .tab.on{color:#fff;border-color:#c79c6e;background:#5a4632} .pfui .status{font-size:14px} .pfui .label{font-size:14px}
.pfui .hc{background:#000;border:1.500px solid #333;border-radius:4px;color:#d8e1d3} .pfui .row{font-size:14px} .pfui .row.alt{background:#ffffff08} .pfui .sel{background:#ffffff1f!important}
.pfui .scroll{background:#0008;border:1px solid #333} .pfui .scroll s,.pfui .track s{background:#8c8c8c;border-radius:2px} .pfui .track{background:#000;border:1px solid #444;border-radius:3px} .pfui .check{background:#000;border:2px solid #333;border-radius:4px}
.sum{width:300px;height:134px}
.tip{display:inline-block;background:#080814f2;border:2px solid #8f8f8f;border-radius:7px;padding:12px 16px;font:17px/24px 'Archivo Narrow';color:#fff;white-space:nowrap} .tip b{font-weight:400;color:#fff;margin-left:4px} .coin{display:inline-block;width:14px;height:14px;border-radius:50%;margin:0 4px 0 2px;vertical-align:-2px;box-shadow:0 0 0 1px #000}
.pad{display:inline-block;padding:26px;background:radial-gradient(circle at 30% 0,#3a2a17,#15100b 70%)}
.hero{position:relative;width:1280px;height:480px;overflow:hidden;background:radial-gradient(900px 500px at 75% 40%,#6b4517,#20140a 60%,#0d0906)}
.hero h1{position:absolute;left:56px;top:70px;font:700 124px/1 Cinzel;background:linear-gradient(#fff3b5,#ffc935 45%,#a86a10);-webkit-background-clip:text;color:transparent;filter:drop-shadow(0 4px 0 #000a)}
.hero h2{position:absolute;left:62px;top:212px;width:460px;font:600 38px/44px 'Archivo Narrow';color:#fff} .hero p{position:absolute;left:62px;top:322px;font:21px/30px 'Archivo Narrow';color:#e6d3b1} 
.hero .a,.hero .b,.hero .c3{position:absolute;filter:drop-shadow(0 14px 22px #000c)} .hero .a{left:690px;top:-34px;transform:rotate(-4deg) scale(.8);opacity:.9} .hero .b{left:610px;top:64px;transform:rotate(-4deg) scale(.86)} .hero .c3{left:505px;top:178px;transform:rotate(-4deg) scale(.92)}
.hero .pfui .win{background:#050505}`

const pages = {
  header: `<div id="shot" class="hero"><div class="a">${search('modern')}</div><div class="b">${search('blizzard')}</div><div class="c3">${search('pfui', { selected: 2 })}</div><h1>aux</h1><h2>Buy low. Sell high.<br>Skip the clicking.</h2><p>The auction house, rebuilt for<br>World of Warcraft 1.12 and Turtle WoW</p></div>`,
  'theme-blizzard': `<div id="shot" class="pad">${search('blizzard', { selected: 2 })}</div>`,
  'theme-modern': `<div id="shot" class="pad">${search('modern', { selected: 2 })}</div>`,
  'theme-pfui': `<div id="shot" class="pad">${search('pfui', { selected: 2 })}</div>`,
  post: `<div id="shot" class="pad">${post('pfui')}</div>`,
  grouped: `<div id="shot" class="pad">${search('pfui', { grouped: 1, query: '<span style="color:#ff9218">Trade Goods</span>', rows: [['Arcanite Bar', 14, 1, 4, '', 57, 0, 1, 22], ['Black Lotus', 9, 1, 4, '', 66, 0, 1, 9], ['Dreamfoil', 41, 20, 4, '', 69, 0, 1, 655], ['Felcloth', 1, 5, 3, 'Threadbare', 41], ['Felcloth', 2, 10, 4, 'Moonpurse', 79, 1], ['Felcloth', 3, 5, 4, 'Lunaweave', 88, 1], ['Felcloth', 1, 20, 2, 'Barkskin', 97, 1], ['Large Brilliant Shard', 17, 5, 3, '', 72, 0, 1, 61], ['Mooncloth', 6, 1, 4, '', 61, 0, 1, 11], ['Righteous Orb', 8, 1, 2, '', 74, 0, 1, 13], ['Runecloth', 96, 20, 4, '', 71, 0, 1, 1804], ['Thorium Bar', 38, 20, 4, '', 75, 0, 1, 540]], selected: 3 })}</div>`,
  tooltip: `<div id="shot" class="pad">${tooltip()}</div>`,
  summary: `<div id="shot" class="pad">${summary()}</div>`,
}

;(async () => {
  const only = process.argv.slice(2)
  const browser = await chromium.launch()
  const page = await browser.newPage({ deviceScaleFactor: 2, viewport: { width: 1300, height: 640 } })
  const html = body => `<!DOCTYPE html><meta charset="utf-8"><style>${CSS}</style>${body}`
  for (const [name, body] of Object.entries(pages)) {
    if (only.length && !only.includes(name)) continue
    await page.setContent(html(body)); await page.evaluate(() => document.fonts.ready)
    await page.locator('#shot').screenshot(name === 'header' ? { path: path.join(OUT, 'header.jpg'), type: 'jpeg', quality: 88 } : { path: path.join(OUT, name + '.png') })
  }
  if (!only.length || only.includes('scan')) {
    // a two-query-page scan: sweep, fill with results arriving, done
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'aux-scan-')), FPS = 15, gif = await browser.newPage({ deviceScaleFactor: 1, viewport: { width: 900, height: 600 } })
    let value = 0
    for (let f = 0; f < 90; f++) {
      const t = f / FPS, pageNo = t < 1.2 ? 0 : Math.min(5, Math.floor((t - 1.2) / .55) + 1), done = t > 4.1, target = done ? 1 : pageNo / 5
      value += (target - value) * Math.min(1, (target >= 1 ? 14 : 6) / FPS)
      if (target - value < .002) value = target
      const status = pageNo === 0 ? { text: 'Scanning auctions...', sweep: (t * .8 % 1) * (204 + 72) - 72 }
        : { text: done ? 'Scan complete' : `Scanning 1 / 1 (Page ${pageNo} / 5)`, fill: value, alpha: Math.max(0, Math.min(1, 1 - (t - 4.7) * 2.5)) }
      const rows = RESULTS.filter((r, i) => (i * 7 % 15) < pageNo * 3)
      await gif.setContent(html(`<div id="shot" class="pad">${search('pfui', { status, rows, selected: t > 5 ? 0 : undefined })}</div>`)); await gif.evaluate(() => document.fonts.ready)
      await gif.locator('#shot').screenshot({ path: path.join(dir, String(f).padStart(3, '0') + '.png') })
    }
    execFileSync('ffmpeg', ['-v', 'error', '-y', '-framerate', String(FPS), '-i', path.join(dir, '%03d.png'), '-vf', 'split[a][b];[a]palettegen=max_colors=128:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle', path.join(OUT, 'scan.gif')])
    fs.rmSync(dir, { recursive: true })
  }
  await browser.close()
})()
