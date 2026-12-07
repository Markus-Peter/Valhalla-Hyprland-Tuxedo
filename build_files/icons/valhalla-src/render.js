(function (root) {
  /* Silhouette renderer. Main shapes are filled with the theme gradient; cuts are
     real holes (an SVG mask), so the icon works on any background; accent is the
     one extra colour (Omarchy's icon_mark). A hard shadow sits under everything. */
  const circ = (x, y, r) => `M${x - r} ${y}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0Z`;
  function shapes(c, paint, accent) {
    let s = '';
    for (const e of c) {
      const [t, a, b, r, w] = e;
      if (t === 'F') s += `<path d="${a}" fill="${paint}"/>`;
      else if (t === 'FT') s += `<path d="${a}" transform="${b}" fill="${paint}"/>`;
      else if (accent && t === 'AFT') s += `<path d="${a}" transform="${b}" fill="${accent}"/>`;
      else if (t === 'S') s += `<path d="${a}" fill="none" stroke="${paint}" stroke-width="${b || 5}" stroke-linecap="round" stroke-linejoin="round"/>`;
      else if (t === 'M') s += `<path d="${circ(a, b, r)}" fill="${paint}"/>`;
      else if (t === 'C') s += `<path d="${circ(a, b, r)}" fill="none" stroke="${paint}" stroke-width="${w || 4}"/>`;
      else if (accent && t === 'AF') s += `<path d="${a}" fill="${accent}"/>`;
      else if (accent && t === 'A') s += `<path d="${a}" fill="none" stroke="${accent}" stroke-width="${b || 4}" stroke-linecap="round" stroke-linejoin="round"/>`;
      else if (accent && t === 'D') s += `<path d="${circ(a, b, r)}" fill="${accent}"/>`;
      else if (accent && t === 'AC') s += `<path d="${circ(a, b, r)}" fill="none" stroke="${accent}" stroke-width="${w || 3.5}"/>`;
    }
    return s;
  }
  function cuts(c) {
    let s = '';
    for (const e of c) {
      const [t, a, b, r] = e;
      if (t === 'X') s += `<path d="${a}" fill="none" stroke="#000" stroke-width="${b || 2.4}" stroke-linecap="round" stroke-linejoin="round"/>`;
      else if (t === 'XF') s += `<path d="${a}" fill="#000"/>`;
      else if (t === 'XFT') s += `<path d="${a}" transform="${b}" fill="#000"/>`;
      else if (t === 'XD') s += `<path d="${circ(a, b, r)}" fill="#000"/>`;
    }
    return s;
  }
  let n = 0;
  function svg(opt, col, tile) {
    const u = ++n, c = opt.c;
    const stone = tile ? `<path d="M9 7Q32 3 55 7Q61 32 57 57Q32 61 7 57Q3 32 9 7Z" fill="${col.body}" stroke="${col.edge}" stroke-width="1.6"/>` : '';
    const sc = tile ? ' transform="translate(32 32) scale(.76) translate(-32 -32)"' : '';
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><defs>` +
      `<linearGradient id="g${u}" x1="0" y1="0" x2="1" y2="1"><stop stop-color="${col.main}"/><stop offset="1" stop-color="${col.end}"/></linearGradient>` +
      `<mask id="m${u}" maskUnits="userSpaceOnUse" x="-8" y="-8" width="80" height="80"><rect x="-8" y="-8" width="80" height="80" fill="#fff"/>${cuts(c)}</mask></defs>${stone}` +
      `<g${sc}><g transform="translate(1.5 2)"><g mask="url(#m${u})">${shapes(c, col.shadow, col.shadow)}</g></g>` +
      `<g mask="url(#m${u})">${shapes(c, `url(#g${u})`, null)}</g>${shapes(c.filter(e => ['AF', 'A', 'D', 'AC', 'AFT'].includes(e[0])), null, col.mark)}</g></svg>`;
  }
  const out = { svg, circ };
  if (typeof module !== 'undefined') module.exports = out; else root.VR = out;
})(this);
