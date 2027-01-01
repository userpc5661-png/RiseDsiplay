# Validate the aspect-fit / black-bar model used by the Swift RDFit report.
def fit(panel_w, panel_h, content_w, content_h):
    pa = max(panel_w, panel_h) / min(panel_w, panel_h)      # landscape long/short
    ca = max(content_w, content_h) / min(content_w, content_h)
    eps = 0.003
    if abs(ca - pa) <= eps:
        mode, used = "fill", 1.0
    elif ca < pa:                 # content less wide than panel -> side bars
        mode, used = "pillarbox", ca / pa
    else:                         # content wider than panel -> top/bottom bars
        mode, used = "letterbox", pa / ca
    return pa, ca, mode, used, 1.0 - used

panel = (2556, 1179)   # iPhone 15 Pro (iPhone16,1) native
cases = {
    "iPad 4:3 (2732x2048)": (2732, 2048),
    "iPad 4:3 (2160x1620)": (2160, 1620),
    "iPad Pro 11 (2388x1668)": (2388, 1668),
    "iPhone native match (2556x1179)": (2556, 1179),
    "iPhone 16 Pro (2622x1206)": (2622, 1206),
    "Pro Max (2868x1320)": (2868, 1320),
}
print(f"panel={panel} aspect={max(panel)/min(panel):.4f}\n")
for name,(w,h) in cases.items():
    pa,ca,mode,used,bar = fit(*panel, w, h)
    print(f"{name:32s} canvasAR={ca:.4f}  {mode:9s}  screen-used={used*100:5.1f}%  black-bars={bar*100:5.1f}%")
