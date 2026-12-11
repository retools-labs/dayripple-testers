"""One round of the consent-bar "turn off analytics" tap check (DEV-ATL request, 12/11).
Usage: python3 scripts/android/consent_tap.py <dir> <round> <wait_seconds>
Fresh first-visit state, wait for the bar, wait <wait_seconds> more, tap "turn off" once,
then print the page address before and after and save both screenshots."""
import io, json, os, re, subprocess, sys, time, urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path
from PIL import Image

LABELS = ["統計をオフ", "關閉統計", "关闭统计", "Turn off analytics", "Tắt thống kê"]
PKG = os.environ.get("APP_ID", "kr.retools.alloshell")


def adb(*a, raw=False):
    r = subprocess.run(["adb", *a], capture_output=True, timeout=90)
    return r.stdout if raw else r.stdout.decode("utf-8", "replace")


def shot(path):
    png = adb("exec-out", "screencap", "-p", raw=True)
    img = Image.open(io.BytesIO(png[png.find(b"\x89PNG"):])).convert("RGB")
    img.resize((img.width // 2, img.height // 2)).save(path)


def nodes():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml")
    xml = adb("exec-out", "cat", "/sdcard/ui.xml")
    try:
        return list(ET.fromstring(xml[xml.find("<"):]).iter("node"))
    except ET.ParseError:
        return []


def find_button():
    for n in nodes():
        label = ((n.get("text") or "") + " " + (n.get("content-desc") or "")).strip()
        b = re.findall(r"\d+", n.get("bounds", ""))
        if len(b) == 4 and len(label) < 30 and any(x in label for x in LABELS):
            x1, y1, x2, y2 = map(int, b)
            if x2 > x1 and y2 > y1:
                return label, (x1 + x2) // 2, (y1 + y2) // 2, (x1, y1, x2, y2)
    return None


def page_url():
    """Address of the WebView page, read over its devtools socket (debug build)."""
    try:
        pid = adb("shell", "pidof", PKG).split()[0]
        adb("forward", "tcp:9333", f"localabstract:webview_devtools_remote_{pid}")
        with urllib.request.urlopen("http://127.0.0.1:9333/json", timeout=10) as r:
            pages = [p for p in json.load(r) if p.get("type") == "page"]
        return pages[0]["url"] if pages else "(no page)"
    except Exception as e:  # the address is extra evidence, screenshots still tell the story
        return f"(unreadable: {type(e).__name__})"


out, rnd, extra = Path(sys.argv[1]), sys.argv[2], int(sys.argv[3])
out.mkdir(parents=True, exist_ok=True)
adb("shell", "am", "force-stop", PKG)
adb("shell", "pm", "clear", PKG)
time.sleep(5)
adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
start, found = time.time(), None
while time.time() - start < 70 and not found:
    found = find_button()
    if not found:
        time.sleep(1)
    if not found and 25 < time.time() - start < 28:  # one launch retry (known runner quirk)
        adb("shell", "monkey", "-p", PKG, "-c", "android.intent.category.LAUNCHER", "1")
seen = time.time() - start
if not found:
    shot(out / f"r{rnd}_nobar.png")
    print(f"ROUND {rnd}: consent bar NOT found after {seen:.0f}s. url={page_url()} screenshot r{rnd}_nobar.png")
    sys.exit(0)
if extra:
    time.sleep(extra)
    found = find_button() or found
url_before = page_url()
shot(out / f"r{rnd}_before.png")
found = find_button() or found  # the bar folds by itself: aim at where the button is now
label, x, y, box = found
adb("shell", "input", "tap", str(x), str(y))
tapped = time.time() - start
time.sleep(4)
shot(out / f"r{rnd}_after4s.png")
still = find_button()
url_after = page_url()
time.sleep(6)
shot(out / f"r{rnd}_after10s.png")
url_late = page_url()
print(f"ROUND {rnd}: extra_wait={extra}s bar_seen_at={seen:.1f}s tapped_at={tapped:.1f}s button='{label}' box={box}")
print(f"  url_before={url_before}")
print(f"  url_after4s={url_after}")
print(f"  url_after10s={url_late}")
print(f"  bar_closed={'no' if still else 'yes'} page_changed={'no' if url_before == url_late == url_after else 'YES'}")
