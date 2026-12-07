#!/usr/bin/env bash
# تنظيف قوي: فلتر همهمة قبل، بصمة ضجة من أهدأ المقاطع (عتبة تكيّفية)، ثم clean_voice.sh
set -euo pipefail
IN="$1"; NAME="$2"
cd "$(dirname "$0")/.."
ffmpeg -v error -y -i "$IN" -ac 1 -ar 48000 -af "highpass=f=95:poles=2,highpass=f=95:poles=2,lowpass=f=12000" "work/${NAME}_hp.wav"
SPANS=$(python3 - "work/${NAME}_hp.wav" <<'PY'
import sys,subprocess,numpy as np
a=np.frombuffer(subprocess.check_output(['ffmpeg','-v','error','-i',sys.argv[1],'-ar','16000','-f','s16le','-']),np.int16)/32768
n=800; w=a[:len(a)//n*n].reshape(-1,n); r=20*np.log10(np.sqrt((w**2).mean(1))+1e-9)
q=r<=np.percentile(r,12)
sp=[];i=0
while i<len(q):
    if q[i]:
        j=i
        while j<len(q) and q[j]: j+=1
        if j-i>=3: sp.append(f"{(i+1)*n/16000:.3f}:{(j-1)*n/16000:.3f}")
        i=j
    else: i+=1
print(",".join(sp))
PY
)
echo "noise spans: $(echo "$SPANS" | tr ',' '\n' | grep -c .)"
bash scripts/clean_voice.sh "work/${NAME}_hp.wav" "$NAME" "$SPANS"
