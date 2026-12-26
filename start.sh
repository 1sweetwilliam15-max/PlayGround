#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"
OPENCODE_WEB_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
export PORT RUNTIME_DIR OPENCODE_WEB_DIR

run() {
  local command="$1"
  printf '+ %q' "$command" >&2
  shift
  printf ' %q' "$@" >&2
  printf '\n' >&2
  /usr/bin/time -p "$command" "$@"
}

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  # The runtime builder installs project dependencies and builds supported Vite apps.
  run node "$RUNTIME_DIR/scripts/default-start.mjs"
  exit $?
fi

if [[ -f "$PROJECT_DIR/index.html" ]]; then
  # A plain static project is served directly from its source directory.
  run node "$RUNTIME_DIR/scripts/default-start.mjs"
  exit $?
fi

# The initial workspace can be empty. Produce a self-contained static preview in
# the project (never in the worker temp directory) so startup remains repeatable.
BUILD_DIR="$PROJECT_DIR/dist"
run mkdir -p "$BUILD_DIR"
cat > "$BUILD_DIR/index.html" <<'HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<meta name="theme-color" content="#080d16"><title>Long Range Vessel — Deep Space Registry</title>
<style>
:root{color-scheme:dark;font-family:Inter,ui-sans-serif,system-ui,-apple-system,"Segoe UI",sans-serif;background:#080d16;color:#e8edf4;font-synthesis:none}*{box-sizing:border-box}html,body{margin:0;min-height:100%;overflow:hidden}body{min-height:100svh;background:radial-gradient(ellipse at 52% 39%,#182432 0,#0b111c 36%,#080d16 72%);display:grid;place-items:center}.stars{position:fixed;inset:0;width:100%;height:100%;opacity:.65}.grain{position:fixed;inset:0;pointer-events:none;opacity:.11;background-image:url("data:image/svg+xml,%3Csvg viewBox='0 0 180 180' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='n'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23n)' opacity='.32'/%3E%3C/svg%3E")}.frame{position:relative;width:min(100vw,1500px);height:min(100svh,980px);min-height:600px;display:flex;flex-direction:column;padding:28px clamp(22px,5vw,78px) 25px;isolation:isolate}.top{display:flex;align-items:center;justify-content:space-between;z-index:2;color:#a7b4c5;font-size:10px;letter-spacing:.19em;text-transform:uppercase}.brand{display:flex;align-items:center;gap:11px;font-weight:700;color:#dce4ef}.sigil{width:23px;height:23px;border:1px solid #728296;border-radius:50%;display:grid;place-items:center;color:#c3d0df;font-size:11px}.status{display:flex;gap:8px;align-items:center;color:#9fbba9}.dot{width:6px;height:6px;border-radius:50%;background:#90d3a6;box-shadow:0 0 10px #90d3a6}.scene{position:absolute;inset:10% 2% 8%;display:grid;place-items:center;overflow:visible}.planet{position:absolute;width:min(29vw,350px);aspect-ratio:1;right:14%;top:13%;border-radius:50%;background:radial-gradient(circle at 32% 28%,#a7b0ae 0,#6c7b7d 13%,#344450 36%,#172634 62%,#0c1723 73%);box-shadow:inset -35px -12px 65px #060a11,0 0 85px #536c7730;opacity:.75}.planet:after{content:"";position:absolute;inset:-11%;border-radius:50%;border:1px solid #a9c1c52b;transform:rotate(-20deg) scaleY(.24)}.ship{position:relative;width:min(92vw,1300px);height:auto;overflow:visible;filter:drop-shadow(0 26px 32px #0009);animation:drift 8s ease-in-out infinite}.ship-wrap{position:relative;z-index:1;width:100%;transform:translateY(20px)}.beam{position:absolute;z-index:-1;left:9%;right:8%;top:52%;height:2px;background:linear-gradient(90deg,transparent,#a5c8dd60 22%,#d3e0e840 68%,transparent);filter:blur(8px)}.bottom{position:relative;z-index:2;margin-top:auto;display:flex;align-items:end;justify-content:space-between;border-top:1px solid #c1d0de23;padding-top:18px}.eyebrow{color:#94a4b7;font-size:9px;letter-spacing:.24em;text-transform:uppercase}.title{font-size:clamp(25px,4vw,43px);letter-spacing:.08em;font-weight:500;margin:7px 0 4px}.subtitle{color:#9aa8b8;font-size:12px;letter-spacing:.04em}.specs{display:flex;gap:clamp(18px,3vw,50px);text-align:right}.spec small{display:block;font-size:8px;letter-spacing:.17em;color:#718195;text-transform:uppercase;margin-bottom:6px}.spec strong{font-weight:500;font-size:11px;letter-spacing:.08em;color:#cbd4df}.scan{display:flex;align-items:center;gap:8px;color:#8e9cae;font:9px ui-monospace,monospace;letter-spacing:.12em;text-transform:uppercase}.scan i{width:42px;height:1px;background:linear-gradient(90deg,#6687a5,transparent)}@keyframes drift{0%,100%{transform:translateY(0) rotate(-.4deg)}50%{transform:translateY(-9px) rotate(.4deg)}}@media(max-width:640px){.frame{min-height:100svh;padding:20px 19px 19px}.top{font-size:7px;letter-spacing:.12em;gap:8px}.brand,.status{white-space:nowrap}.scene{inset:16% -16% 18%}.ship-wrap{width:min(100vw,1300px);justify-self:center;transform:translateY(0)}.planet{width:48vw;right:11%;top:17%}.bottom{align-items:start;gap:18px;flex-direction:column}.specs{width:100%;justify-content:space-between;text-align:left;gap:8px}.spec small{font-size:7px}.spec strong{font-size:9px}.scan{position:static;align-self:flex-end;margin-top:0}.subtitle{font-size:10px}}
</style>
</head>
<body>
<canvas class="stars" aria-hidden="true"></canvas><div class="grain"></div>
<main class="frame" aria-label="Deep space vessel registry">
<header class="top"><div class="brand"><span class="sigil">✳</span> ORBITAL ARCHIVE <span style="opacity:.45">/</span> FLEET RECORD 07</div><div class="status"><i class="dot"></i> TELEMETRY NOMINAL</div></header>
<section class="scene" aria-label="Exterior view of the Asterion long-range exploration vessel"><div class="planet"></div><div class="beam"></div><div class="ship-wrap">
<svg class="ship" viewBox="0 0 1500 690" role="img" aria-labelledby="shiptitle shipdesc" xmlns="http://www.w3.org/2000/svg"><title id="shiptitle">Asterion, deep-range exploration vessel</title><desc id="shipdesc">A massive, detailed, long-range spacecraft with layered armored hull, forward sensor spine, docking modules, radiator arrays and illuminated engine bells.</desc><defs>
<linearGradient id="hull" x1=".12" y1=".08" x2=".83" y2=".91"><stop stop-color="#bac5c8"/><stop offset=".16" stop-color="#77868b"/><stop offset=".34" stop-color="#46545c"/><stop offset=".56" stop-color="#27343d"/><stop offset=".79" stop-color="#58666c"/><stop offset="1" stop-color="#1b252e"/></linearGradient><linearGradient id="top" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#e1e5df"/><stop offset=".12" stop-color="#9da9a9"/><stop offset=".39" stop-color="#59666a"/><stop offset=".7" stop-color="#37434a"/><stop offset="1" stop-color="#18232b"/></linearGradient><linearGradient id="wing" x1="0" y1="0" x2=".75" y2="1"><stop stop-color="#c1c9c5"/><stop offset=".22" stop-color="#6d7a7e"/><stop offset=".52" stop-color="#35434b"/><stop offset=".78" stop-color="#667278"/><stop offset="1" stop-color="#202a33"/></linearGradient><linearGradient id="engine" x1="0" y1="0" x2="1" y2="0"><stop stop-color="#07101b"/><stop offset=".42" stop-color="#1c4661"/><stop offset=".74" stop-color="#9fd9ee"/><stop offset="1" stop-color="#effdff"/></linearGradient><linearGradient id="glass" x1="0" y1="0" x2="0" y2="1"><stop stop-color="#aacbd4"/><stop offset=".45" stop-color="#355c6c"/><stop offset="1" stop-color="#182a36"/></linearGradient><filter id="glow"><feGaussianBlur stdDeviation="7" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter><pattern id="panels" width="42" height="25" patternUnits="userSpaceOnUse"><path d="M0 24.5H41M41.5 0V24" stroke="#dae1df" stroke-opacity=".12" stroke-width="1"/></pattern></defs>
<!-- extended radiator trusses -->
<g stroke="#89979b" stroke-width="5" fill="#35434b"><path d="M490 309 323 141 294 146 448 327M1001 309l171-168 30 5-158 189"/><path d="m447 331-170-124-15 12 151 129m598-17 171-126 15 13-150 130" stroke-width="3"/></g>
<g fill="#1f303a" stroke="#8f9c9d" stroke-width="2"><path d="m279 131 74-35 186 218-44 30z"/><path d="m1223 131-74-35-186 218 44 30z"/></g>
<g fill="url(#panels)" opacity=".8"><path d="m285 135 68-29 176 209-33 25z"/><path d="m1217 135-68-29-176 209 33 25z"/></g>
<g stroke="#b0c0c0" stroke-width="2" opacity=".7"><path d="m297 127 195 224M316 117l193 226M1205 127l-195 224M1186 117l-193 226"/></g>
<!-- great wing-like thermal radiators -->
<path d="m393 321-288-93-56 22 226 160 140 24 90-60z" fill="url(#wing)" stroke="#bbc5c3" stroke-width="3"/><path d="m1107 321 288-93 56 22-226 160-140 24-90-60z" fill="url(#wing)" stroke="#bbc5c3" stroke-width="3"/>
<path d="m128 247 252 84m-222-70 222 76m-194-63 198 69m1008-96-252 84m222-70-222 76m194-63-198 69" stroke="#d4dcda" stroke-opacity=".25" stroke-width="2"/>
<path d="m286 378 194-14 58-39-82 82-124-7zm928 0-194-14-58-39 82 82 124-7z" fill="#17242d" stroke="#849195" stroke-width="2"/>
<!-- engine block and aft armor -->
<path d="m492 280 52-63h414l52 63v166l-64 44H556l-64-44z" fill="#1d2b34" stroke="#a4b0af" stroke-width="3"/><path d="m523 287 39-43h378l38 43v141l-45 33H568l-45-33z" fill="url(#hull)" stroke="#bdc5c1" stroke-width="2"/>
<path d="m534 299 43-35h351l43 35v19H534zm0 99h437v16l-42 25H576l-42-25z" fill="#26343c" stroke="#919d9e" stroke-width="2"/>
<g fill="#0b141e" stroke="#89989b" stroke-width="3"><path d="m562 415 45 5-12 130-43-4z"/><path d="m893 420 45-5 10 131-43 4z"/><path d="m639 420 35 2-3 137-35-1z"/><path d="m826 422 35-2 3 137-35 1z"/></g>
<g filter="url(#glow)" fill="url(#engine)"><ellipse cx="575" cy="551" rx="19" ry="31"/><ellipse cx="660" cy="563" rx="17" ry="28"/><ellipse cx="840" cy="563" rx="17" ry="28"/><ellipse cx="925" cy="551" rx="19" ry="31"/></g>
<!-- central pressure hull -->
<path d="m747 54 40 42 36 61 31 101 38 123-39 89-63 74-43 67-31-67-64-74-39-89 38-123 31-101 36-61z" fill="url(#top)" stroke="#d2d8d2" stroke-width="4"/>
<path d="m747 71 23 41 27 59 25 91 32 111-34 84-53 66-20 39-21-39-53-66-34-84 32-111 25-91 27-59z" fill="url(#hull)" stroke="#929f9e" stroke-width="2"/>
<path d="m747 72v489m-63-405 63-22 63 22m-98 122 98-15m-130 103 130-4m-160 94 160 14m-110 76 110 0" fill="none" stroke="#d8dfd9" stroke-opacity=".3" stroke-width="2"/>
<!-- bridge and observation windows -->
<path d="m698 184 49-15 49 15 12 48-61 20-61-20z" fill="#263943" stroke="#d4dcd7" stroke-width="3"/><path d="m703 194 44-13 44 13 8 28-52 18-52-18z" fill="url(#glass)" stroke="#71919c" stroke-width="2"/><path d="m747 184v53m-40-40 40 12 40-12" fill="none" stroke="#b7d4d9" stroke-opacity=".56" stroke-width="2"/>
<!-- armor seams, access hatches and markings -->
<g fill="none" stroke="#e0e5dd" stroke-opacity=".38" stroke-width="2"><path d="m674 278 73 15 73-15m-177 69 104 16 104-16m-175 81 71 17 71-17m-132 70 61 19 61-19m-96 75 35 22 35-22"/><path d="m641 295-28 87 33 18m207-105 28 87-33 18"/></g>
<g fill="#c5d0cb"><rect x="675" y="298" width="16" height="4" rx="2"/><rect x="803" y="298" width="16" height="4" rx="2"/><rect x="654" y="367" width="12" height="4" rx="2"/><rect x="828" y="367" width="12" height="4" rx="2"/><rect x="684" y="457" width="13" height="3" rx="1.5"/><rect x="797" y="457" width="13" height="3" rx="1.5"/></g>
<g fill="#e4bd7e"><path d="m672 321h24v5h-24zm126 0h24v5h-24zM645 396h18v5h-18zm186 0h18v5h-18z"/></g>
<!-- forward sensor mast and antennae -->
<path d="m747 57V20m0 20-31-19m31 13 31-19m-51 47-46-15m112 0 46-15" fill="none" stroke="#c5ceca" stroke-width="4"/><circle cx="747" cy="18" r="6" fill="#d9e5e3"/><circle cx="715" cy="18" r="4" fill="#91b9c8"/><circle cx="779" cy="12" r="4" fill="#91b9c8"/>
<!-- small nav lights -->
<g filter="url(#glow)"><circle cx="104" cy="251" r="5" fill="#e3a578"/><circle cx="1396" cy="251" r="5" fill="#8bcce3"/><circle cx="747" cy="93" r="4" fill="#e7d69e"/></g>
<g fill="#c6d0ce" font-family="system-ui,sans-serif" letter-spacing="3"><text x="704" y="353" font-size="10" transform="rotate(-8 704 353)">ASTERION</text><text x="708" y="371" font-size="6" opacity=".8">LRV • 07</text></g>
<!-- docking pods -->
<g fill="#56646a" stroke="#b3bcba" stroke-width="2"><path d="m449 281-45-23-26 9 12 33 47 18z"/><path d="m1045 281 45-23 26 9-12 33-47 18z"/><path d="m466 453-49 14-20 26 43 16 45-30z"/><path d="m1028 453 49 14 20 26-43 16-45-30z"/></g>
<g fill="#d9bc85"><circle cx="408" cy="279" r="4"/><circle cx="1092" cy="279" r="4"/><circle cx="424" cy="484" r="3"/><circle cx="1076" cy="484" r="3"/></g>
</svg></div></section>
<footer class="bottom"><div><div class="eyebrow">Long-range exploration vessel · Kepler-class</div><h1 class="title">ASTERION</h1><div class="subtitle">A city-sized home, built to cross the dark between stars.</div></div><div class="specs"><div class="spec"><small>Overall length</small><strong>1,284 METERS</strong></div><div class="spec"><small>Commissioned</small><strong>2189.04</strong></div><div class="spec"><small>Current position</small><strong>KEPLER-442 · 0.7 AU</strong></div></div><div class="scan"><i></i> EXTERIOR SCAN 07</div></footer>
</main>
<script>
const c=document.querySelector('.stars'),x=c.getContext('2d');let w,h,stars=[];function resize(){const d=Math.min(devicePixelRatio||1,2);w=c.width=innerWidth*d;h=c.height=innerHeight*d;c.style.width=innerWidth+'px';c.style.height=innerHeight+'px';stars=Array.from({length:Math.round(innerWidth*innerHeight/2100)},()=>({x:Math.random()*w,y:Math.random()*h,r:Math.random()*1.3*d,a:.2+Math.random()*.7,p:Math.random()*6}))}function paint(t){x.clearRect(0,0,w,h);for(const s of stars){const a=s.a*(.72+.28*Math.sin(t/1300+s.p));x.fillStyle=`rgba(206,222,233,${a})`;x.beginPath();x.arc(s.x,s.y,s.r,0,Math.PI*2);x.fill()}requestAnimationFrame(paint)}addEventListener('resize',resize);resize();requestAnimationFrame(paint);
</script>
</body></html>
HTML
run chmod 644 "$BUILD_DIR/index.html"

# Record the deployable directory using only worker metadata outside the project.
run mkdir -p "$OPENCODE_WEB_DIR"
run node -e 'const fs=require("node:fs");const path=require("node:path");const project=process.argv[1],directory=process.argv[2],file=process.argv[3];fs.writeFileSync(file,JSON.stringify({project,directory:path.resolve(directory)}))' "$PROJECT_DIR" "$BUILD_DIR" "$OPENCODE_WEB_DIR/deployment-output.json"

# Serve the built static directory in the foreground; the controller owns its tmux session.
cd "$BUILD_DIR"
run env -u OPENCODE_WEB_DIR PORT="$PORT" RUNTIME_DIR="$RUNTIME_DIR" node "$RUNTIME_DIR/scripts/default-start.mjs"
