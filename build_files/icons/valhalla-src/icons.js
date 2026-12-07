/* Valhalla icons, round 3: ten serious, heraldic silhouettes (after the Viking icon sets
   Markus sent). 64x64 grid. F fill, S solid stroke [d,w], M disc, C ring [x,y,r,,w],
   X cut stroke [d,w], XF cut fill, XD cut disc, AF/A/D/AC accent (the one extra colour). */
(function (root) {
  const F = d => ['F', d], S = (d, w) => ['S', d, w], M = (x, y, r) => ['M', x, y, r], C = (x, y, r, w) => ['C', x, y, r, w];
  const X = (d, w) => ['X', d, w], XF = d => ['XF', d], XD = (x, y, r) => ['XD', x, y, r];
  const AF = d => ['AF', d], A = (d, w) => ['A', d, w], D = (x, y, r) => ['D', x, y, r], AC = (x, y, r, w) => ['AC', x, y, r, w];
  const o = (x, y, r) => `M${x - r} ${y}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0Z`;
  const f1 = v => +v.toFixed(2);
  // Claude's spark: round-ended rays of uneven length, as a stroke path
  const LENS = [1, .74, .9, .68, .97, .78, .88, .7, 1, .76, .92, .72];
  function spark(cx, cy, r0, r1, rot = -84) {
    let d = '';
    for (let i = 0; i < 12; i++) {
      const a = (rot + i * 30) * Math.PI / 180, l = r1 * LENS[i];
      d += `M${f1(cx + Math.cos(a) * r0)} ${f1(cy + Math.sin(a) * r0)}L${f1(cx + Math.cos(a) * l)} ${f1(cy + Math.sin(a) * l)}`;
    }
    return d;
  }
  // a ring of short rune-like notches, for carved bands
  function notches(cx, cy, r, n, len) {
    let d = '';
    for (let i = 0; i < n; i++) {
      const a = (i * 360 / n - 90) * Math.PI / 180;
      const x0 = cx + Math.cos(a) * (r - len / 2), y0 = cy + Math.sin(a) * (r - len / 2);
      const x1 = cx + Math.cos(a) * (r + len / 2), y1 = cy + Math.sin(a) * (r + len / 2);
      d += `M${f1(x0)} ${f1(y0)}L${f1(x1)} ${f1(y1)}`;
      // every third notch gets a small branch, so the band reads as runes, not a ruler
      if (i % 3 === 0) { const b = a + 0.6, mx = (x0 + x1) / 2, my = (y0 + y1) / 2; d += `M${f1(mx)} ${f1(my)}L${f1(mx + Math.cos(b) * len * .5)} ${f1(my + Math.sin(b) * len * .5)}`; }
    }
    return d;
  }
  // square-ish rune stone with a chipped top, sitting on a ground line
  const slab = 'M13 55L12.5 17L16 11L22 9.5L26 12L31 8L38 9L43 7.5L49 12L51.5 18L51 55Z';
  const slabInset = 'M17 51L16.5 19L19 15L24 14L28 16L32 12.5L37 13.5L42 12L46.5 15.5L48 20L47.5 51Z';
  const ground = 'M7 55h50v4H7z';
  const cracks = 'M31 8l1.5 4.5-2 3M51.3 31l-3.5 2.5 1 4M12.6 40l3 1.5';

  const I = {
    terminal: [
      { n: 'Rune stone with a prompt (your pick)', c: [F(slab), F(ground), X(slabInset, 1.2), X(cracks, 1.2), X('M22 25L32 33L22 41', 3.8), X('M35 43H45', 3.8)] },
    ],
    claudecode: [
      { n: "Rune stone with Claude's spark (your pick)", c: [F(slab), F(ground), X(slabInset, 1.2), X(cracks, 1.2), X(spark(32, 33, 0, 13), 3.4)] },

    ],
    claude: [
      { n: 'Spark in a rune ring (your pick)', c: [C(32, 32, 28, 2.2), X(notches(32, 32, 28, 36, 3.6), 1), S(spark(32, 32, 0, 22), 5.2)] },
    ],
    firefox: [
      { n: 'Fox in a rune ring (your pick)', c: [
        C(32, 32, 26.5, 5), X(notches(32, 32, 26.5, 40, 3.4), 1.1),
        F('M12 41L7 38.5Q10 35 15 33Q18 27 23.5 24L25 12L31 20Q34 19 37 20.5L42.5 12.5L43 24Q49 29 49.5 37Q49 46 40 51Q33 53.5 27 50Q22 46 19 42Z'),
        XF('M24.5 31.5Q27.5 29 31 30.5Q28 33 24.5 31.5Z'), X('M26.5 15.5L28 21M41 16.5L40 22', 1.3),
        X('M33 36Q38 33 41 37Q43 41 39 44Q35 46 33 42Q32 39 35 39', 1.4), X('M23 39Q27 41 31 40M44 26Q47 30 47 35', 1.3),
        AF('M44 55Q56 50 57 38Q60 48 54 55Q50 59 44 58Z')] }
    ],
    settings: [
      { n: 'Round shield (your pick)', c: [
        F(o(32, 32, 28)), X(o(32, 32, 23.5), 1.6),
        X('M32 8.5V55.5M8.5 32H55.5', 4), X('M20 10.5V53.5M44 10.5V53.5', 1),
        XD(32, 12.5, 1.3), XD(51.5, 32, 1.3), XD(32, 51.5, 1.3), XD(12.5, 32, 1.3),
        XD(18.2, 18.2, 1.3), XD(45.8, 18.2, 1.3), XD(45.8, 45.8, 1.3), XD(18.2, 45.8, 1.3),
        XD(32, 32, 9.5), AF(o(32, 32, 7.2))] },
    ],
    monitor: [
      { n: 'Raven, knotwork wing (your pick)', c: [
        F('M4 20L13 17.5Q16 11 23 11Q30 11 33 17Q40 22 47 30L60 47L53 46L57 53L49 50L50 56Q42 52 36 48Q28 46 22 41Q16 35 16 26Z'),
        XD(20, 16.5, 1.6),
        X('M27 23Q36 26 43 36Q46 41 50 46M25 30Q33 32 39 40M24 36Q30 38 34 43', 1.4),
        X('M33 28Q31 33 35 35Q38 31 33 28M40 37Q38 41 42 43', 1.2),
        S('M27 45L25 56M25 56l-4 2M25 56l3 2M33 47L33 57M33 57l-4 1.5M33 57l3.5 1.5', 2.2),
        AF('M10 58h44v3H10z')] },
    ],
    steam: [
      { n: 'Rune wheel (your pick)', c: [C(41, 23, 18, 1.6), F(o(41, 23, 13)), XD(41, 23, 5.2), X(o(41, 23, 9.2), 1.2), F(o(19, 43, 9)), XD(19, 43, 3.6), S('M25.5 37L34 29', 5.5), S('M3 35L12 40', 4.4)] },

    ],
    bazaar: [
      { n: 'Longship (your pick)', c: [
        F('M8 40Q32 47 56 40L52 49Q32 54 12 49Z'),
        X('M12 45Q32 50 52 45', 1),
        S('M54 42Q60 33 57 24Q55 18 57 14', 3.2), F('M55 15Q56 9 61 9L62 12L59 13L60 16Q57 17 55 15Z'), XD(58.5, 11.2, .8),
        S('M10 42Q4 33 8 26Q11 22 9 19Q6 18 6 21', 3),
        S('M32 41V5', 2.2), F('M32 3l7 2-7 2z'),
        F('M16 10Q32 7 48 10L46 33Q32 31 18 33Z'), X('M23 9V32M29.5 8.2V31.4M36 8.2V31.4M42 8.9V32', 1.8),
        D(17, 42.4, 3), D(24.5, 44, 3), D(32, 44.6, 3), D(39.5, 44, 3), D(47, 42.4, 3),
        S('M6 58q5-2.5 10 0t10 0 10 0 10 0 10 0', 1.4)] },

    ],
    files: [
      { n: 'Iron-bound chest', c: [
        F('M9 29h46v26H9z'), F('M9 27Q10 11 32 11Q54 11 55 27Z'),
        X('M18 12v43M46 12v43M9 28h46', 2.4),
        XD(13.5, 34, 1.1), XD(13.5, 50, 1.1), XD(50.5, 34, 1.1), XD(50.5, 50, 1.1), XD(23, 50, 1.1), XD(41, 50, 1.1),
        X('M12 42l3 1M51 20l2 2', 1),
        AF('M27 26h10v11l-5 5-5-5z')] },
    ],
    vscode: [
      { n: 'Ribbon with knotwork (your pick)', c: [
        F('M44 4L58 11V53L44 60Z'), S('M44 9L14 37M44 55L14 27', 7.2), F('M6.5 27l7-3 6.5 8-6.5 8-7-3z'),
        X('M44 9V55', 1.8),
        X('M51 16Q47 20 51 24Q55 28 51 32Q47 36 51 40Q55 44 51 48', 1.2), X('M51 16Q55 20 51 24Q47 28 51 32Q55 36 51 40Q47 44 51 48', 1.2)] },
    ],
  };
  function spokes(n, r0, r1, cx = 32, cy = 32, rot = -90) {
    let d = '';
    for (let i = 0; i < n; i++) { const a = (rot + i * 360 / n) * Math.PI / 180; d += `M${f1(cx + Math.cos(a) * r0)} ${f1(cy + Math.sin(a) * r0)}L${f1(cx + Math.cos(a) * r1)} ${f1(cy + Math.sin(a) * r1)}`; }
    return d;
  }
  // ---- the rest of the set, in the round-3 style Markus approved ----
  const plaque = 'M8 8h48v48H8z';
  const plaqueIn = 'M13 13h38v38H13z';
  const page = 'M14 5h26l12 12v42H14z';
  const pageFold = 'M40 5v12h12';
  const cubeP = 'M32 5L56 17L56 46L32 59L8 46L8 17Z';
  const roundShield = (r = 27) => o(32, 32, r);

  Object.assign(I, {
    files: [
      { n: 'Filing cabinet (after the original)', c: [
        F('M14 6h36l2 3v47l-2 2H14l-2-2V9z'),
        X('M12 22h40M12 39h40', 2.2),
        XF('M27 13h10v4H27zM27 29h10v4H27zM27 46h10v4H27z'),
        X('M16 10l2 2M48 10l-2 2M16 54l2-2M48 54l-2-2', 1.4),
        AF('M28 14h8v2h-8zM28 30h8v2h-8zM28 47h8v2h-8z')] },
    ],
    browser: [
      { n: 'Three-part shield', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XD(32, 32, 11.5), X('M41 27L58 22M23 27L17 9M32 43L26 58', 3.2), AF(o(32, 32, 8))] },
    ],
    update: [
      { n: 'Rune stone with Tiwaz', c: [F(slab), F(ground), X(slabInset, 1.2), X(cracks, 1.2), X('M32 46V22M32 21L23 30M32 21L41 30', 4)] },
    ],
    neovim: [
      { n: 'N on a carved diamond', c: [F('M32 2L62 32L32 62L2 32Z'), X('M32 8L56 32L32 56L8 32Z', 1.2), XF('M20 19L25.5 16L39 37V18.5L44 21V45L38.5 48L25 27V45.5L20 43Z')] },
    ],
    zed: [
      { n: 'Z on a rune plaque', c: [F(plaque), X(plaqueIn, 1.2), XF('M19 19h26v6L28 39h17v6H19v-6L36 25H19z'), X('M8 8l4 4M56 8l-4 4M8 56l4-4M56 56l-4-4', 1.2)] },
    ],
    cursor: [
      { n: 'Carved cube', c: [F(cubeP), X('M8 17L32 30L56 17M32 30V59', 2.2), X('M20 35v14M44 35v14', 1), AF('M32 5L56 17L32 30L8 17Z')] },
    ],
    opencode: [
      { n: 'Stone window (after the original)', c: [S('M11 9h42v46H11z', 5.5), X('M11 9h42v46H11z', 1), F('M20 33h24v14H20z'), X('M20 40h24', 1)] },
    ],
    chatgpt: [
      { n: 'Interlaced knot', c: [C(32, 23, 12.5, 4.6), C(23.5, 38, 12.5, 4.6), C(40.5, 38, 12.5, 4.6), X('M27.5 30.5l3 3.6M36.5 30.5l-3 3.6M29 47.3h6', 1.8), C(32, 33, 28, 1.6)] },
    ],
    podman: [
      { n: 'Longship with cargo', c: [F('M6 40Q32 47 58 40L54 50Q32 55 10 50Z'), S('M56 42Q61 33 58 25Q56 20 59 17', 3), S('M8 42Q3 34 7 27', 3), F('M13 24h12v14H13zM27 24h12v14H27zM20 9h12v14H20z'), X('M13 31h12M27 31h12M20 16h12', 1.2), D(47, 33, 5)] },
    ],
    docker: [
      { n: 'Whale with crates', c: [F('M3 33Q6 54 30 54Q52 53 60 33Q55 29 50 33L3 33Z'), F('M9 21h10v10H9zM21 21h10v10H21zM33 21h10v10H33zM21 9h10v10H21z'), X('M14 21v10M26 21v10M38 21v10M26 9v10', 1), XD(15, 41, 1.8), X('M8 44q12 8 30 4', 1.2), D(56, 22, 3)] },
    ],
    distrobox: [
      { n: 'Crate within a crate', c: [F(cubeP), X('M8 17L32 30L56 17M32 30V59', 2.2), XF('M38 36L50 30V42L38 48Z'), AF('M40.5 38.5L47.5 35V41L40.5 44.5Z')] },
    ],
    github: [
      { n: 'Yggdrasil in a rune ring', c: [C(32, 32, 28, 3), X(notches(32, 32, 28, 40, 2.6), .9), F(o(32, 25, 15)), X('M32 38V13M32 26L22 17M32 22L42 14M32 31L22 26M32 29L43 23', 2.2), F('M29 36h6l1.5 10 6 5H21.5l6-5z'), X('M32 40v11M32 47l-6 4M32 47l6 4', 1.2)] },
    ],
    speech: [
      { n: 'Gjallarhorn with voice', c: [F('M5 46Q5 38 12 36Q24 33 32 22Q35 16 33 9L39 10Q44 22 37 33Q27 47 12 50Q6 51 5 46Z'), X('M13 37l3 9M21 34l4 8M28 28l5 6', 1.6), A('M45 27q5 6 0 12M51 21q10 12 0 24', 3.2)] },
    ],
    lmstudio: [
      { n: 'Carved planks (after the original)', c: [F('M8 10h30v7H8zM16 22h34v7H16zM11 34h30v7H11zM20 46h36v7H20z'), X('M14 10v7M30 10v7M22 22v7M42 22v7M18 34v7M34 34v7M28 46v7M48 46v7', 1), D(46, 13.5, 3.4)] },
    ],
    chrome: [
      { n: 'Triskele shield', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XD(32, 32, 11.5), X('M32 21Q38 8 52 12M41.5 37.5Q50 49 42 58M22.5 37.5Q8 39 6 26', 3.2), AF(o(32, 32, 8))] },
    ],
    brave: [
      { n: 'Lion helm', c: [F('M18 6L46 6L55 20L51 40L32 59L13 40L9 20Z'), X('M20 10L44 10L50 21L47 37L32 52L17 37L14 21Z', 1.2), XF('M19 25l9 3-8 3zM45 25l-9 3 8 3z'), X('M32 16V41M27 44l5 5 5-5', 2), X('M22 37l-4 4M42 37l4 4', 1.2)] },
    ],
    zen: [
      { n: 'Ripples in a rune ring', c: [C(32, 32, 28, 3), X(notches(32, 32, 28, 40, 2.6), .9), S('M32 13A19 19 0 1 1 13 32', 4), S('M32 21A11 11 0 1 1 21 32', 4), D(32, 32, 4)] },
    ],
    tor: [
      { n: 'Onion in a rune ring', c: [C(32, 32, 28, 3), X(notches(32, 32, 28, 40, 2.6), .9), F('M32 11Q50 30 32 54Q14 30 32 11Z'), X('M32 19Q43 32 32 47Q21 32 32 19M32 28Q37 34 32 41Q27 34 32 28', 1.6), A('M32 11q3-5 8-5', 2.6)] },
    ],
    discord: [
      { n: 'Horned helm face', c: [F('M12 22Q32 14 52 22Q60 37 53 50Q32 58 11 50Q4 37 12 22Z'), F('M14 22Q4 16 4 4Q10 13 19 17ZM50 22Q60 16 60 4Q54 13 45 17Z'), XF(o(23.5, 37, 5) + o(40.5, 37, 5)), X('M14 28Q32 22 50 28', 1.2)] },
    ],
    slack: [
      { n: 'Interlaced hash', c: [S('M24 8V56M40 8V56M8 24H56M8 40H56', 6.4), X('M20.5 20v8M43.5 36v8M36 20.5h8M20 43.5h8', 2.4)] },
    ],
    signal: [
      { n: 'Speech ring', c: [F('M32 5A27 27 0 1 1 14 52L5 58L9 46A27 27 0 0 1 32 5Z'), X(notches(32, 32, 23, 36, 2.6), 1), X(o(32, 32, 16), 2.6)] },
    ],
    telegram: [
      { n: 'Plane on a round shield', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XF('M14 31L48 18L41 47L30 39L26 47L25 36Z'), F('M30 39L44 22L26 36Z')] },
    ],
    thunderbird: [
      { n: 'Rune-sealed letter', c: [F('M5 14h54v36H5z'), X('M5 14L32 35L59 14M5 50L25 31M59 50L39 31', 2.2), AF(o(46, 45, 9)), X('M46 39v12M43 42l3 3 3-3', 1.8)] },
    ],
    zoom: [
      { n: 'Camera on a round plate', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XF('M15 24h22v16H15zM39 29l10-6v18l-10-6z')] },
    ],
    teams: [
      { n: 'T on a plaque with a clansman', c: [F('M5 14h32v36H5z'), XF('M11 21h20v5h-7.5v18h-5V26H11z'), F(o(47, 18, 6)), F('M38 30Q40 26 47 26Q58 26 58 40V50H40V32Z'), X('M40 32v18', 1.2)] },
    ],
    writer: [
      { n: 'Page with rune lines', c: [F(page), XF(pageFold), X('M21 25h24M21 32h24M21 39h24M21 46h15', 2.4), AF('M41 6l10 10h-10z')] },
    ],
    calc: [
      { n: 'Page with a carved grid', c: [F(page), XF(pageFold), X('M20 25h26M20 35h26M20 45h26M20 25v26M33 25v26M46 25v26', 2), AF('M41 6l10 10h-10z')] },
    ],
    impress: [
      { n: 'Page with a banner', c: [F(page), XF(pageFold), XF('M20 24h24l-4 6 4 6H20z'), X('M20 24v28M20 46h26', 2), AF('M41 6l10 10h-10z')] },
    ],
    onlyoffice: [
      { n: 'Stacked planks', c: [F('M32 6L58 18L32 30L6 18Z'), F('M9.5 26.5L32 37L54.5 26.5L58 30L32 42L6 30Z'), AF('M9.5 38.5L32 49L54.5 38.5L58 42L32 54L6 42Z'), X('M32 6L32 30', 1)] },
    ],
    obsidian: [
      { n: 'Carved crystal', c: [F('M32 4L50 21L45 55L21 60L12 30Z'), X('M32 4L28 34L21 60M28 34L45 55M28 34L50 21M28 34L12 30', 1.6)] },
    ],
    notion: [
      { n: 'N on a rune tablet', c: [F('M10 9L45 6L56 15V55L19 58L10 50Z'), X('M10 14L19 18V57M19 18L55 15', 1.6), XF('M25 25h6l11 18V25h5v27h-6L30 34v18h-5z')] },
    ],
    calculator: [
      { n: 'Reckoning board (after the original)', c: [F('M13 4h38l3 3v50l-3 3H13l-3-3V7z'), XF('M16 9h32v12H16z'), XF('M16 26h7v7h-7zM28.5 26h7v7h-7zM41 26h7v7h-7zM16 37h7v7h-7zM28.5 37h7v7h-7zM16 48h7v7h-7zM28.5 48h7v7h-7z'), AF('M41 37h7v18h-7z'), F('M20 14h12v3H20z')] },
    ],
    calendar: [
      { n: 'Calendar with a sun wheel', c: [F('M8 10h48v46H8z'), X('M8 20h48', 2.4), S('M20 5v9M44 5v9', 3.6), X(o(32, 38, 11), 2), X('M32 27v22M21 38h22M24.2 30.2l15.6 15.6M39.8 30.2L24.2 45.8', 1.4), AF(o(32, 38, 3.6))] },
    ],
    papers: [
      { n: 'Book with a clasp', c: [F('M5 12Q19 7 32 13Q45 7 59 12V52Q45 47 32 54Q19 47 5 52Z'), X('M32 13V54M11 21q8-2 15 1M11 29q8-2 15 1M11 37q8-2 15 1M38 22q8-3 15-1M38 30q8-3 15-1', 1.8), AF('M54 25h8v12h-8z')] },
    ],
    bitwarden: [
      { n: 'Split shield', c: [F('M10 6H54V30Q52 48 32 60Q12 48 10 30Z'), X('M14 10H50V30Q48 45 32 55Q16 45 14 30Z', 1.2), XF('M32 15H45V30Q44 41 32 49Z')] },
    ],
    onepassword: [
      { n: 'Keyhole ring', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XF(o(32, 26, 6.5) + 'M28.5 28h7l2.5 17h-12z')] },
    ],
    keepassxc: [
      { n: 'Padlock with a rune', c: [S('M20 29V21Q20 9 32 9Q44 9 44 21V29', 6), F('M10 27h44v31H10z'), X('M14 31h36v23H14z', 1.2), XF(o(32, 39, 4.6) + 'M29.5 41h5l1 9h-7z')] },
    ],
    vlc: [
      { n: 'Striped cone', c: [F('M24 46L32 9L40 46Z'), F('M8 46h48l-4 11H12z'), X('M26.5 33h11M24.8 40.5h14.4', 3), AF('M28 23h8l1.2 5h-10.4z')] },
    ],
    mpv: [
      { n: 'Play in a rune ring', c: [C(32, 32, 28, 3), X(notches(32, 32, 28, 40, 2.6), .9), F(o(32, 32, 21)), XF('M26 20L45 32L26 44Z')] },
    ],
    spotify: [
      { n: 'Three carved arcs', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), X('M16 24Q32 18 48 26M18 33Q32 28 46 35M20 42Q32 38 43 43', 3.8)] },
    ],
    obs: [
      { n: 'Shield with three blades', c: [F(roundShield()), X(notches(32, 32, 24, 36, 3), 1), XF(o(32, 32, 9)), X('M32 23Q22 12 32 6M39.8 36.5Q53 36 50 47M24.2 36.5Q15 47 9 42', 3.4), AF(o(32, 32, 5.5))] },
    ],
    kdenlive: [
      { n: 'Film strip', c: [F('M11 5h42v54H11z'), XF('M14 9h4v4h-4zM14 19h4v4h-4zM14 29h4v4h-4zM14 39h4v4h-4zM14 49h4v4h-4zM46 9h4v4h-4zM46 19h4v4h-4zM46 29h4v4h-4zM46 39h4v4h-4zM46 49h4v4h-4z'), XF('M22 9h20v21H22zM22 34h20v21H22z'), AF('M28 37l9 7.5-9 7.5z')] },
    ],
    gimp: [
      { n: 'Wolf head with a brush', c: [F('M8 36L18 30Q22 20 28 16L27 6L35 13Q46 14 51 22Q56 30 54 40Q52 50 42 55L34 58Q32 50 26 46Q18 44 8 36Z'), XF('M30 25q4-3 8 0q-4 3-8 0z'), X('M38 34Q44 38 44 46M32 40Q36 44 36 50M20 37l-5-2', 1.3), A('M4 30L20 46', 3.4)] },
    ],
    inkscape: [
      { n: 'Ink mountain', c: [F('M4 44L22 12L31 25L39 17L60 44Z'), XF('M22 12L28 22L23 26L17 20Z'), X('M10 40l6-9M50 40l-6-8', 1.2), AF('M16 50q4-4 8 0t-8 0zM36 53q4-4 8 0t-8 0z')] },
    ],
    krita: [
      { n: 'Torch', c: [S('M15 58L33 34', 6), X('M19 52l4 2M24 46l4 2', 1.4), F('M31 36Q24 20 38 7Q37 17 45 18Q48 10 44 4Q62 15 53 31Q46 39 31 36Z'), X('M38 31Q36 23 42 17', 1.8)] },
    ],
    loupe: [
      { n: 'Fjord picture', c: [F('M5 10h54v44H5z'), XF('M10 15h44v28L41 29L33 38L24 25L10 41Z'), X('M5 49h54', 1.2), D(44, 22, 4)] },
    ],
    heroic: [
      { n: 'Sword on a shield', c: [F('M12 8H52V30Q50 47 32 58Q14 47 12 30Z'), X('M16 12H48V30Q46 44 32 53Q18 44 16 30Z', 1.2), XF('M30 15h4v26l-2 4-2-4z'), XF('M23 41h18v3H23z'), XF('M30.5 44h3v6h-3z')] },
    ],
    lutris: [
      { n: 'Otter in a rune ring', c: [C(32, 32, 28, 3), X(notches(32, 32, 28, 40, 2.6), .9), F('M12 40Q14 24 28 22Q36 21 42 16Q46 13 50 16Q52 20 48 22Q50 30 44 38Q36 46 24 46Q16 46 12 40Z'), XD(46, 18.5, 1.4), X('M20 38Q28 34 36 36', 1.4)] },
    ],
    bottles: [
      { n: 'Bottle with a rune label', c: [F('M26 4h12v10q0 4 4 7t4 9V58H18V30q0-6 4-9t4-7z'), X('M26 9h12', 1.4), AF('M18 34h28v14H18z'), X('M28 37l4 4 4-4M32 41v5', 1.6)] },
    ],
    minecraft: [
      { n: 'Turf-topped crate', c: [F(cubeP), X('M8 17L32 30L56 17M32 30V59', 2.2), X('M14 33v16M20 36v16M44 36v16M50 33v16', 1), AF('M32 5L56 17L32 30L8 17Z')] },
    ],
    retroarch: [
      { n: 'Carved gamepad', c: [F('M8 22Q32 14 56 22Q64 40 54 50Q46 46 40 40H24Q18 46 10 50Q0 40 8 22Z'), X('M18 25v12M12 31h12', 3), XD(44, 27, 2.8), XD(50, 34, 2.8), X('M12 24Q32 18 52 24', 1.2)] },
    ],
    sober: [
      { n: 'Tilted rune stone', c: [F('M15 6L59 14L50 58L6 50Z'), X('M18.5 11L54 17.5L46.5 53.5L11 47Z', 1.2), XF('M28 26L40 28.5L37.5 40.5L25.5 38Z')] },
    ],
    baobab: [
      { n: 'Tree rings', c: [F(roundShield()), X(o(32, 32, 21) + o(32, 32, 14.5) + o(32, 32, 8), 1.6), X('M32 32L44 8', 1.4), AF('M32 32L58 24A27 27 0 0 0 45 8Z')] },
    ],
    flatseal: [
      { n: 'Shield with a key', c: [F('M10 6H54V30Q52 48 32 60Q12 48 10 30Z'), X('M14 10H50V30Q48 45 32 55Q16 45 14 30Z', 1.2), XF(o(26, 24, 6.5) + 'M29.5 27l15 15-3.5 3.5-3-3-2.5 2.5-3-3 2.5-2.5-9-9z')] },
    ],
    warehouse: [
      { n: 'Longhouse', c: [F('M3 32Q32 4 61 32L55 32V56H9V32Z'), X('M8 30Q32 9 56 30', 1.2), XF('M27 56V41h10v15z'), X('M15 38v12M49 38v12', 2), F('M3 32L0 23l7 6zM61 32l3-9-7 6z')] },
    ],
    gearlever: [
      { n: 'Lever on a crate', c: [F('M7 33h50v25H7z'), X('M7 45.5h50M23 33v25M41 33v25', 1.4), S('M23 33L44 10', 4.4), D(46, 9, 6)] },
    ],
    localsend: [
      { n: 'Ring of runes (after the original)', c: [C(32, 32, 25, 6), X(notches(32, 32, 25, 12, 7), 3), F(o(32, 32, 12)), XD(32, 32, 4), AF(o(32, 32, 2.6))] },
    ],
    appimage: [
      { n: 'Sealed crate', c: [F(cubeP), X('M8 17L32 30L56 17M32 30V59', 2.2), X('M14 33v16M50 33v16', 1), AF(o(44, 42, 6))] },
    ],
    fallback: [
      { n: 'Blank rune stone', c: [F(slab), F(ground), X(slabInset, 1.2), X(cracks, 1.2), X('M24 31h16M27 38h10', 1.6)] },
    ],
    freecad: [
      { n: 'F with a cog', c: [F('M8 5h40v10H19v10h20v9H19v25H8z'), X('M12 9h32M12 9v46', 1), F(o(46, 46, 9)), S(spokes(8, 9, 14.5, 46, 46), 4.4), XD(46, 46, 4.2)] },
    ],
    solidcraft: [
      { n: 'Solid block', c: [F(cubeP), X('M8 17L32 30L56 17M32 30V59', 2.4), AF('M56 17V46L32 59V30Z'), X('M14 23v18M20 26v18', 1)] },
    ],
    mitcad: [
      { n: 'Dividers', c: [F(o(32, 9, 6)), XD(32, 9, 2.2), S('M29.5 13L14 58M34.5 13L50 58', 4.4), S('M19 42Q32 35 45 42', 2.4), A('M8 60h48', 2.6)] },
    ],
    cadcraft: [
      { n: 'Set square', c: [F('M8 58V6L58 58Z'), XF('M16 50V27L39 50Z'), X('M8 18h4M8 28h4M8 38h4M8 48h4M20 58v-4M30 58v-4M40 58v-4', 1.4)] },
    ],
    photocraft: [
      { n: 'Fox, ArtCraft plaque', c: [S(plaque, 4), F('M14 44L9 41Q12 38 16 36Q19 30 24 27L26 15L31 22Q34 21 37 22.5L42 15L43 26Q48 31 48 39Q47 47 40 50Q33 52 28 49Q23 46 20 44Z'), XF('M25 33q3-2.5 6-1q-3 3-6 1z'), X('M33 38Q37 36 40 39Q41 43 37 45', 1.3)] },
    ],
    lightcraft: [
      { n: 'Lynx, ArtCraft plaque', c: [S(plaque, 4), F('M17 26L18 13L25 21Q32 19 39 21L46 13L47 26Q50 40 41 47L32 51L23 47Q14 40 17 26Z'), XF('M22 31l7 2.5-6 2zM42 31l-7 2.5 6 2z'), X('M18 13v-3M46 13v-3M13 39l9-1M13 44l9-3M51 39l-9-1M51 44l-9-3', 1.3)] },
    ],
    filmcraft: [
      { n: 'Owl, ArtCraft plaque', c: [S(plaque, 4), F('M15 17Q24 23 32 21Q40 23 49 17Q51 41 41 49L32 53L23 49Q13 41 15 17Z'), XF(o(25, 31, 5.4) + o(39, 31, 5.4)), F(o(25, 31, 2.3) + o(39, 31, 2.3)), XF('M30 39h4l-2 5z')] },
    ],
    vectorcraft: [
      { n: 'Dragon, ArtCraft plaque', c: [S(plaque, 4), F('M13 42Q15 28 30 25L28 15L35 22L40 16L40 24L52 30L44 34L49 40Q39 39 33 44Q26 49 15 48Z'), XD(39, 28, 1.6), X('M22 41q5-5 11-4', 1.4)] },
    ],
    effectcraft: [
      { n: 'Sleipnir, ArtCraft plaque', c: [S(plaque, 4), F('M18 51Q18 34 26 28L29 15L34 24Q45 26 49 36L46 39L40 36Q35 36 33 41Q31 46 33 51Z'), XD(38, 30, 1.6), X('M24 33q3 6 1 12M21 38q2 6 0 11', 1.3)] },
    ],
    pdfcraft: [
      { n: 'Bear, ArtCraft plaque', c: [S(plaque, 4), F(o(20, 19, 5) + o(44, 19, 5)), F('M18 25Q18 17 32 17Q46 17 46 25Q50 43 32 51Q14 43 18 25Z'), XF(o(26, 31, 2.2) + o(38, 31, 2.2)), XF('M28 38Q32 35 36 38L32 43Z')] },
    ],
    designcraft: [
      { n: 'Cat, ArtCraft plaque', c: [S(plaque, 4), F('M17 29L17 14L27 23Q32 22 37 23L47 14L47 29Q48 45 32 51Q16 45 17 29Z'), XF('M22 33q4-3 7 0q-3.5 3-7 0zM35 33q4-3 7 0q-3.5 3-7 0z'), XF('M30 41h4l-2 3z')] },
    ],
    soundcraft: [
      { n: 'Raven, ArtCraft plaque', c: [S(plaque, 4), F('M13 25L20 23Q23 17 29 17Q35 17 37 22Q44 26 50 36L45 36L48 42L41 40Q35 45 28 42Q21 38 21 31Z'), XD(26, 21.5, 1.3), X('M30 27Q38 30 42 37M28 33Q34 35 37 40', 1.2), S('M29 43l-1 7M34 43l0 7', 2)] },
    ],
  });

  // ---- round 5: redraws for the icons Markus commented on ----
  const FT = (d, t) => ['FT', d, t], AFT = (d, t) => ['AFT', d, t];
  // a tapering horn along a curve: returns {outline, bands(ts)} in 64-grid units
  function horn(pt, w, steps = 60) {
    const L = [], Rr = [], nrm = t => { const a = pt(Math.max(0, t - .01)), b = pt(Math.min(1, t + .01)); const dx = b[0] - a[0], dy = b[1] - a[1], l = Math.hypot(dx, dy) || 1; return [-dy / l, dx / l]; };
    for (let i = 0; i <= steps; i++) { const t = i / steps, p = pt(t), n = nrm(t), h = w(t) / 2; L.push([p[0] + n[0] * h, p[1] + n[1] * h]); Rr.push([p[0] - n[0] * h, p[1] - n[1] * h]); }
    const outline = 'M' + L.concat(Rr.reverse()).map(q => `${f1(q[0])} ${f1(q[1])}`).join('L') + 'Z';
    const bands = ts => ts.map(t => { const p = pt(t), n = nrm(t), h = w(t) / 2 + .6; return `M${f1(p[0] + n[0] * h)} ${f1(p[1] + n[1] * h)}L${f1(p[0] - n[0] * h)} ${f1(p[1] - n[1] * h)}`; }).join('');
    return { outline, bands };
  }
  // a hand-cut cog: teeth of slightly uneven width, as one path
  function cog(cx, cy, r0, r1, n, jit) {
    let d = '';
    for (let i = 0; i < n; i++) {
      const j = jit[i % jit.length], a0 = (i / n) * 2 * Math.PI - Math.PI / 2, step = 2 * Math.PI / n;
      const t0 = a0 + step * (.18 + j), t1 = a0 + step * (.62 - j * .6), b0 = a0 + step * (.27 + j), b1 = a0 + step * (.55 - j * .6);
      const P = (a, r) => `${f1(cx + Math.cos(a) * r)} ${f1(cy + Math.sin(a) * r)}`;
      d += (i ? 'L' : 'M') + P(a0, r0) + 'L' + P(t0, r0) + 'L' + P(b0, r1 - j * 6) + 'L' + P(b1, r1 - j * 4) + 'L' + P(t1, r0);
    }
    return d + 'Z';
  }
  const JIT = [0, .04, -.03, .02, -.04, .03, 0, -.02, .05];

  // spiral ram's horn for dictation
  const spiral = horn(t => { const a = 0.35 + t * 3.4 * Math.PI, r = 24.5 - t * 20; return [31 + Math.cos(a) * r, 31 + Math.sin(a) * r]; }, t => 15 * Math.pow(1 - t, 1.3) + 1.4, 140);
  // Viking war horn, mouth on the right, tip curling up on the left
  const war = horn(t => [56 - t * 46, 26 + Math.sin(t * Math.PI) * 14 - t * t * 18], t => 19 * Math.pow(1 - t, 1.15) + 1.8, 80);
  const owlBody = 'M14 6L22 14Q32 11 42 14L50 6L50 22Q54 34 50 44Q44 53 32 55Q20 53 14 44Q10 34 14 22Z';

  Object.assign(I, {
    browser: [
      { n: 'Owl, seeker of the night', c: [F(owlBody), XD(24, 25, 7), XD(40, 25, 7), D(24, 25, 3.4), D(40, 25, 3.4),
        X('M15 17Q24 14 31 22M49 17Q40 14 33 22', 1.4), X('M29 32l3 5 3-5', 1.6), X('M18 35Q20 45 27 51M46 35Q44 45 37 51', 1.4),
        X('M28 41l4 2 4-2M28.5 46l3.5 1.8 3.5-1.8', 1.2), S('M5 58Q32 54 59 59', 3), S('M27 55l-1 3M31 55v3M37 55l1 3', 1.8)] }
      ],
    settings: [
      { n: 'Hand-cut cog with runes', c: [F(cog(32, 32, 21, 29, 9, JIT)), F(o(32, 32, 21.5)), XD(32, 32, 8), X(o(32, 32, 15), 1.4), X(notches(32, 32, 15, 24, 4), 1.1)] }
      ],
    vscode: [
      { n: 'Original ribbon, engraved', c: [FT('M23.15 2.587L18.21.21a1.494 1.494 0 0 0-1.705.29l-9.46 8.63-4.12-3.128a.999.999 0 0 0-1.276.057L.327 7.261A1 1 0 0 0 .326 8.74L3.899 12 .326 15.26a1 1 0 0 0 .001 1.479L1.65 17.94a.999.999 0 0 0 1.276.057l4.12-3.128 9.46 8.63a1.492 1.492 0 0 0 1.704.29l4.942-2.377A1.5 1.5 0 0 0 24 20.06V3.939a1.5 1.5 0 0 0-.85-1.352zm-5.146 14.861L10.826 12l7.178-5.448v10.896z', 'translate(4 4) scale(2.333)'),
        X('M53 12Q50 16 53 20Q56 24 53 28Q50 32 53 36Q56 40 53 44Q50 48 53 52M53 12Q56 16 53 20Q50 24 53 28Q56 32 53 36Q50 40 53 44Q56 48 53 52', 1.1),
        X('M41 8.5L12 33M8 19l4 3M8 45l4-3', 1), X('M41 55.5L12 31', 1)] },
    ],
    neovim: [
      { n: 'Rough-hewn rune N', c: [F('M31 3L35 4.5L46 15L47 17L60 30L61 34L50 44.5L48 45L34 60L30 61L18 49L17 47.5L4 35L3 31L15 19.5L17 18Z'), X('M31.5 8L56 32.5L32.5 56L8 31.5Z', 1.1), X('M21.5 42.5L22.2 22.5L41 41.5L42 21.8', 4.4), X('M47 17l-3 2M17 47.5l3-2', 1.1)] },
    ],
    zed: [
      { n: 'Rough-hewn rune Z', c: [F('M9 10L14 7L33 8.5L50 6L56 11L57 30L55.5 54L50 57.5L30 56L12 57L7 52L8.5 30Z'), X('M13 13L32 13.5L51 11.5L52 31L50.5 52L31 51L12.5 52L12 31Z', 1.1), X('M20 21.5L44 20.5L20.5 44L45 43', 4.4), X('M33 8.5l1 4M57 30l-4 1M7.5 41l4 .5', 1.1)] },
    ],
    speech: [
      { n: "Spiral ram's horn", c: [F(spiral.outline), X(spiral.bands([.07, .2, .33, .46]), 1.1), A('M52 52q4 4 0 8M57 47q7 7 0 15', 2.6)] },
    ],
    signal: [
      { n: 'Viking horn', c: [F(war.outline), X(war.bands([.08, .38, .7]), 2.2), X(war.bands([.02]), 1)] }
      ],
    thunderbird: [
      { n: 'Pigeon with a scroll', c: [F('M4 37L15 33Q23 28 35 28Q41 24 47 22Q53 21 55 25L61 27L55 28.5Q53 34 46 37Q36 42 22 40L11 43Z'),
        F('M21 30Q19 16 10 5Q25 8 33 18Q39 9 51 4Q46 18 38 29Z'), X('M17 11Q23 18 25 28M27 13Q30 20 31 28M45 10Q40 19 36 28', 1.2), XD(51.5, 24.5, 1.3), X('M16 35Q26 33 34 35', 1.1),
        S('M32 40l-2 6M37 40l0 6', 1.8), AF('M20 46h26v8H20z' + o(20, 50, 4) + o(46, 50, 4))] },
    ],
    gearlever: [
      { n: 'Anvil', c: [F('M4 17h40Q55 17 61 12Q61 23 51 26L44 28Q40 31 40 37H44V41H20V37H24Q24 31 18 28L11 26Q4 24 4 17Z'), F('M15 41h34v5l5 6H10l5-6z'), X('M8 21h34M22 33l4 2', 1.2), X('M30 44l2 -2 2 2', 1.2), D(50, 8, 1.8), D(56, 5, 1.4), D(45, 4, 1.2)] }
      ],
    lutris: [
      { n: 'Original otter, our colours', c: [FT('m21.231 18.89.001-.002c-1.293 3.243-5.218 5.232-9.447 5.105C5.3 23.993 0 18.48 0 11.906S5.276.001 11.785.001c1.793 0 3.493.406 5.015 1.13.081-.177.271-.544.451-.557.238-.017.374.137.526.309.154.172.46.429.46.429s1.393-.481 2.955.377c1.563.858 1.783 1.116 2.09 1.716.152.301.195.829.2 1.282a.796.796 0 0 0-.07-.003c-.496 0-.96.455-.96 1.08 0 .263.082.496.215.678l-.01.007a1.505 1.505 0 0 0-.132.01 18.704 18.704 0 0 0-.389-.142 2.53 2.53 0 0 1-.82-.472 1.402 1.402 0 0 0-1.196-2.112c-.383 0-.73.156-.982.41-.472-.271-1.174-.482-2.527-.565l-.407-.011c-2.282.012-3.611.279-5.979 1.301-.603.283-1.206.615-1.785 1.001-.423.3-.639.67-.709 1.137a1.326 1.326 0 0 0 1.23 1.373h.042c1.27.06 2.039 1.99 2.063 2.497.004.05.004.023.003.08-.032.727-.37 1.267-1.088 1.246a1.231 1.231 0 0 1-.976-.494c-.063-.077-.103-.172-.159-.254-.666-1.081-1.732-1.36-2.771-1.523-.438-.068-1.073-.122-1.31.25a8.28 8.28 0 0 0-.577 3.063c-.02 5.036 4.041 9.118 9.026 9.118 2.575 0 5.349-.952 6.993-2.7l-.035.03c-1.772 1.473-4.66 1.941-6.027 1.941-4.302 0-7.818-3.232-7.818-7.578 0-1.276.288-2.396.814-3.36.495.183.947.483 1.28 1.022a.24.24 0 0 0 .013.021c.064.092.111.197.182.284.424.524.881.658 1.342.68h.01c.43.013.768-.12 1.024-.342.347-.3.55-.79.577-1.382v-.014c.002-.085 0-.053-.004-.112-.024-.376-.333-1.318-.906-2.027-.266-.331-.587-.607-.95-.774l.12-.074c.756-.457 2.364-.977 4.592-.638 1.13.173 2.055.419 3.483.879 1.657.534 2.579 1.279 3.854 1.427.15.017.301.018.45.003.41 1.129.634 2.35.634 3.621 0 2.068-.59 3.995-1.611 5.62zm1.947-12.274s-.115.201-.364.322c-.103.05-.282-.075-.45.1-.359.726.516 1.332.923 1.315.408-.017.73-.432.712-.793-.017-.558-.82-.944-.82-.944zm.234-1.432c.255 0 .462.26.462.58 0 .32-.207.58-.462.58-.254 0-.46-.26-.46-.58 0-.32.206-.58.46-.58zm-3.292-.951c.492 0 .89.403.89.9a.895.895 0 0 1-.89.898.895.895 0 0 1-.89-.899c0-.496.399-.899.89-.899z', 'translate(4 4) scale(2.333)')] },
    ],
    solidcraft: [
      { n: 'Original mark, our colours', c: [
        FT('M530 521.17 L691.797 427.912 L691.797 655.928 L907.594 531.545 L907.594 740.159 L530 957.8 ZM116.406 510.769 L116.406 303.529 L494 521.17 L494 957.8 L314.203 854.167 L314.203 624.777 ZM134.374 272.334 L512 53.364 L691.828 157.015 L476.117 282.846 L673.752 396.761 L512 489.993 Z', 'translate(7.5 4) scale(.0619) translate(-116.4 -53.4)'),
        AFT('M547.883 282.66 L709.797 188.211 L709.797 375.985 ZM727.797 593.626 L727.797 407.136 L889.571 500.381 Z', 'translate(7.5 4) scale(.0619) translate(-116.4 -53.4)')] },
    ],
  });

  const out = { ICONS: I };
  if (typeof module !== 'undefined') module.exports = out; else root.VALHALLA = out;
})(this);
