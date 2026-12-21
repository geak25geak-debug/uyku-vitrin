# -*- coding: utf-8 -*-
"""Uyku vitrin sitesini kanallar.json + ../kanal-paneli/yayinlar.json'dan uretir -> index.html"""
import json, re, html, pathlib
B = pathlib.Path(__file__).resolve().parent
cfg = json.loads((B/"kanallar.json").read_text(encoding="utf-8-sig"))
try:
    yay = json.loads((B.parent/"kanal-paneli"/"yayinlar.json").read_text(encoding="utf-8-sig"))
except Exception:
    yay = []
def vid(link):
    m = re.search(r"(?:shorts/|v=|youtu\.be/)([\w-]{11})", link or "")
    return m.group(1) if m else None
e = html.escape
kart = []
for k in cfg["kanallar"]:
    son = [y for y in yay if y.get("kanal") == k["ad"] and vid(y.get("link"))]
    son = sorted(son, key=lambda y: y.get("tarih",""), reverse=True)[:3]
    th = "".join(f'<a class="th" href="{e(y["link"])}" target="_blank" rel="noopener"><img src="https://img.youtube.com/vi/{vid(y["link"])}/hqdefault.jpg" alt="{e(y.get("baslik",""))}" loading="lazy"></a>' for y in son)
    th = f'<div class="ths">{th}</div>' if th else '<p class="soon">New videos every day</p>'
    btn = f'<a class="btn" href="{e(k["youtube"])}?sub_confirmation=1" target="_blank" rel="noopener">Subscribe on YouTube</a>' if k.get("youtube") else ""
    kart.append(f'<section class="card"><h2>{k.get("ikon","")} {e(k["ad"])}</h2><p>{e(k["tanitim"])}</p>{th}{btn}</section>')
sos = " ".join(f'<a href="{e(u)}" target="_blank" rel="noopener">{e(n)}</a>' for n,u in cfg["sosyal"].items())
page = f"""<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Sleep Sounds Collection — Hearthlight, Frostpine, Moonsleep</title>
<meta name="description" content="Cozy sleep sounds: sleeping kittens, a golden puppy by the sea and calm moonlit scenes.">
<style>
*{{box-sizing:border-box}}body{{margin:0;min-height:100vh;background:#0b1026;color:#e8ecff;font-family:system-ui,-apple-system,Segoe UI,Roboto,sans-serif;display:flex;justify-content:center;padding:28px 16px}}
main{{width:100%;max-width:440px;position:relative}}
.stars{{position:fixed;inset:0;pointer-events:none;background-image:radial-gradient(1px 1px at 20% 30%,#fff8,transparent),radial-gradient(1px 1px at 70% 15%,#fff6,transparent),radial-gradient(1px 1px at 40% 80%,#fff5,transparent),radial-gradient(1px 1px at 85% 60%,#fff7,transparent),radial-gradient(1px 1px at 10% 70%,#fff5,transparent);animation:tw 4s ease-in-out infinite alternate}}
@keyframes tw{{from{{opacity:.5}}to{{opacity:1}}}}@media (prefers-reduced-motion:reduce){{.stars{{animation:none}}}}
h1{{text-align:center;font-weight:600;font-size:24px;margin:0 0 4px}}.sub{{text-align:center;color:#a9b3e0;margin:0 0 22px}}
.card{{background:#161d44;border:1px solid #2a3470;border-radius:16px;padding:16px;margin-bottom:14px}}
.card h2{{font-size:18px;margin:0 0 4px}}.card p{{color:#a9b3e0;margin:0 0 12px;font-size:14px;line-height:1.5}}
.ths{{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-bottom:12px}}.th img{{width:100%;aspect-ratio:3/4;object-fit:cover;border-radius:10px;display:block}}
.soon{{font-style:italic}}.btn{{display:block;text-align:center;background:#e8ecff;color:#0b1026;text-decoration:none;font-weight:600;padding:11px;border-radius:10px}}
.btn:hover{{background:#fff}}.soc{{display:flex;justify-content:center;gap:20px;margin:20px 0 6px}}.soc a{{color:#c9d1ff;text-decoration:none}}
footer{{text-align:center;color:#6f79a8;font-size:12px}}
</style></head><body><div class="stars"></div><main>
<h1>🌙 Sleep Sounds Collection</h1><p class="sub">Cozy scenes to fall asleep to</p>
{''.join(kart)}
<nav class="soc">{sos}</nav><footer>No tracking, no cookies. Sweet dreams.</footer>
</main></body></html>"""
(B/"index.html").write_text(page, encoding="utf-8")
open(B/".nojekyll","w").close()
print("index.html olusturuldu")
