import os
from PIL import Image
import numpy as np
from scipy.ndimage import label

base_path = r'C:\Users\abner\.gemini\antigravity\scratch\pandilla-kombat\assets\characters\abner'
dirs = sorted([d for d in os.listdir(base_path) if os.path.isdir(os.path.join(base_path, d))])

ground_anims = {'block', 'cast_code', 'cast_sudo', 'coldbrew', 'crouch', 'espresso', 'heavy', 'hitstun', 'idle', 'ko', 'l1', 'l2', 'l3', 'sweep', 'walk'}
air_anims = {'air', 'jump', 'jump_fwd', 'jump_back'}

print(f'AUDITING {len(dirs)} ANIMATIONS OF ABNER...\n')

all_pass = True
audit_report = []

for d in dirs:
    dp = os.path.join(base_path, d)
    files = sorted(os.listdir(dp))
    
    pngs = [f for f in files if f.endswith('.png')]
    imports = [f for f in files if f.endswith('.png.import')]
    orphans = [f for f in files if not (f.endswith('.png') or f.endswith('.png.import')) or f.endswith('_contact.png') or f.endswith('.gif')]
    
    status_orphans = 'OK' if len(orphans) == 0 else f'FAIL: {orphans}'
    if len(orphans) > 0 or len(pngs) != len(imports):
        all_pass = False
        
    canvas_sizes = set()
    bots = []
    heights = []
    widths = []
    chroma_issues = 0
    noise_issues = 0
    ground_anchor_fails = 0
    
    for f in pngs:
        fp = os.path.join(dp, f)
        im = Image.open(fp)
        canvas_sizes.add(im.size)
        arr = np.array(im)
        alpha = arr[:, :, 3]
        mask = alpha > 10
        if not np.any(mask):
            continue
        
        ys, xs = np.where(mask)
        y0, y1 = int(ys.min()), int(ys.max() + 1)
        x0, x1 = int(xs.min()), int(xs.max() + 1)
        
        bot = y1
        h = y1 - y0
        w = x1 - x0
        bots.append(bot)
        heights.append(h)
        widths.append(w)
        
        # Ground anchor check: target 487 with max tolerance 2px -> [485, 489]
        if d in ground_anims:
            if bot < 485 or bot > 489:
                ground_anchor_fails += 1
                all_pass = False
        elif d in air_anims:
            if bot > 488: # should never sink below ground baseline
                ground_anchor_fails += 1
                all_pass = False
                
        # Chroma check
        r = arr[:, :, 0].astype(np.float32)
        g = arr[:, :, 1].astype(np.float32)
        b = arr[:, :, 2].astype(np.float32)
        dom_g = g - np.maximum(r, b)
        dom_m = np.minimum(r, b) - g
        g_spill = (dom_g > 40) & (g > 100) & mask
        m_spill = (dom_m > 40) & (np.minimum(r, b) > 100) & mask
        if np.any(g_spill) or np.any(m_spill):
            chroma_issues += int(np.sum(g_spill) + np.sum(m_spill))
            all_pass = False
            
        # Noise check (< 10 px)
        labeled, num_features = label(mask)
        for i in range(1, num_features + 1):
            if np.sum(labeled == i) < 10:
                noise_issues += 1
                all_pass = False
                
    res_str = '512x512' if canvas_sizes == {(512, 512)} else str(canvas_sizes)
    bot_summary = f'[{min(bots)}..{max(bots)}]' if bots else '[]'
    h_summary = f'[{min(heights)}..{max(heights)}], avg={np.mean(heights):.1f}' if heights else '[]'
    
    report_entry = {
        'anim': d,
        'type': 'Ground' if d in ground_anims else 'Aerial',
        'frames': len(pngs),
        'resolution': res_str,
        'bots': bot_summary,
        'heights': h_summary,
        'orphans': status_orphans,
        'chroma_issues': chroma_issues,
        'noise_issues': noise_issues,
        'ground_anchor_fails': ground_anchor_fails
    }
    audit_report.append(report_entry)
    
    print(f"{d:12s} ({report_entry['type']:6s}): {report_entry['frames']:2d} frames | Res: {res_str} | Bot: {bot_summary:10s} | H: {h_summary:22s} | Orphans: {status_orphans} | ChromaErr: {chroma_issues} | NoiseErr: {noise_issues} | AnchorErr: {ground_anchor_fails}")

print(f"\nOVERALL VERIFICATION RESULT: {'ALL TESTS PASSED PERFECTLY!' if all_pass else 'SOME ISSUES FOUND!'}")
