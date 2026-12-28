#!/bin/sh
# Records which code is busy, so build-mac.sh can keep that code fast and shrink the rest.
# Run on the Mac after big changes. An old recording is safe: the app still works, but new busy code may run slower.
set -eu
cd "$(dirname "$0")"
PATH="$HOME/.blood/bin:$PATH"
W=$(mktemp -d /tmp/bleedout-profile.XXXXXX)
trap 'rm -rf "$W"' EXIT
python3 - "$W" <<'P'
import struct, math, zipfile, sys
O = sys.argv[1] + '/'
n = 500
ring = [(math.cos(i*2*math.pi/n), math.sin(i*2*math.pi/n)) for i in range(n)]
P = [(a*(3+c), b*(3+c), s) for a, b in ring for c, s in ring]
T = []
for i in range(n):
    for j in range(n):
        a = i*n+j; b = ((i+1) % n)*n+j; c = ((i+1) % n)*n+(j+1) % n; d = i*n+(j+1) % n
        T += [(a, b, c), (a, c, d)]
with open(O+'t.stl', 'wb') as f:
    f.write(b'\0'*80 + struct.pack('<I', len(T)))
    f.write(b''.join(struct.pack('<12fH', 0, 0, 0, *P[a], *P[b], *P[c], 0) for a, b, c in T))
x = '<model><resources><object id="1"><mesh><vertices>' + ''.join('<vertex x="%f" y="%f" z="%f"/>' % p for p in P)
x += '</vertices><triangles>' + ''.join('<triangle v1="%d" v2="%d" v3="%d"/>' % t for t in T)
x += '</triangles></mesh></object></resources><build><item objectid="1"/></build></model>'
with zipfile.ZipFile(O+'t.3mf', 'w', zipfile.ZIP_DEFLATED) as z: z.writestr('3D/3dmodel.model', x)
for i in range(3): open(O+'same%d' % i, 'wb').write(b'bleed'*1000000)
open(O+'list', 'w').write(''.join('5000000\t1\t%d\t%ssame%d\n' % (i, O, i) for i in range(3)))
P
mkdir "$W/raw"
for e in main bench.main; do
  blood build "bleedout.$e" --release --opt=z --lto=full --pgo=generate="$W/raw" -o "$W/$e"
done
"$W/main" --render "$W/t.stl" "$W/o.png"
"$W/main" --render "$W/t.3mf" "$W/o.png"
"$W/main" --copies "$W/list" "$W/out" "$W/memory"
sips -s format jpeg "$W/o.png" --out "$W/p.jpg" >/dev/null
for i in 1 2 3 4; do cp "$W/p.jpg" "$W/p$i.jpg"; printf '1\t1\t%s\t%s\n' "$i" "$W/p$i.jpg"; done > "$W/photos"
"$W/main" --similar "$W/photos" "$W/out2" "$W/memory2"
"$W/bench.main"
xcrun llvm-profdata merge -sparse -o assets/bleedout.profdata "$W"/raw/*.profraw
echo "Recorded assets/bleedout.profdata"
