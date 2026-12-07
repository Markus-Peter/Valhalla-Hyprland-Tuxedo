#!/usr/bin/python3
"""Preview page for ring-variants.py output: boot splash plus small sizes."""
import sys, pathlib, re
d = pathlib.Path(sys.argv[1]); cells = ""
for f in sorted(d.glob("a*.svg")):
    s = re.sub(r"<!--.*?-->", "", f.read_text())
    sized = lambda n: s.replace("<svg ", f'<svg width="{n}" height="{n}" ', 1)
    title = f.stem.split("-", 1)[0].upper() + " · " + f.stem.split("-", 1)[1].replace("-", " ")
    cells += f'<section><h2>{title}</h2><div class="splash">{sized(200)}<div class="spin"><i></i><i></i><i></i></div></div><div class="row"><div class="sm">{sized(48)}{sized(24)}</div><div class="lt">{sized(48)}{sized(24)}</div></div></section>'
(d/"index.html").write_text("""<!doctype html><meta charset=utf-8><title>Valhalla logo – variations of A</title><style>body{margin:0;padding:20px;background:#1b1b1f;color:#ccc;font:14px 'Cascadia Code',monospace}
h1{font-weight:500;font-size:20px;margin:0 0 14px}main{display:grid;grid-template-columns:repeat(3,1fr);gap:16px}section{background:#26262b;border-radius:12px;padding:10px}
.splash{background:radial-gradient(circle at 50% 40%,#16161c,#050507 70%);border-radius:8px;padding:22px 0 16px;display:flex;flex-direction:column;align-items:center;gap:18px;color:#d9c79b}
.row{display:flex;gap:8px;margin-top:8px}.sm,.lt{flex:1;display:flex;justify-content:center;align-items:center;gap:14px;border-radius:8px;padding:8px}.sm{background:#050507;color:#d9c79b}.lt{background:#f1ede4;color:#2b2620}
h2{margin:0 0 8px;font-size:13px;font-weight:500}.spin{display:flex;gap:8px}.spin i{width:6px;height:6px;border-radius:50%;background:#d9c79b;opacity:.35}.spin i:nth-child(2){opacity:.9}</style>
<h1>Variations of A – branches &amp; roots in a ring</h1><main>""" + cells + "</main>")
