"""Fills a debug build with the demo data of the store screenshots and restarts it.

Usage: python3 tool/seed_demo.py <adb serial> <light|dark>
It replaces everything the app has stored on that device.
"""
import datetime as dt, json, os, subprocess, sys, tempfile
from xml.sax.saxutils import escape
serial, theme = sys.argv[1], sys.argv[2]
PKG = "com.anushyasr.proportions_calculator"
ADB = [os.path.expanduser("~/Library/Android/sdk/platform-tools/adb"), "-s", serial]
def sh(*a): return subprocess.run([*ADB, "shell", *a], check=True, capture_output=True, text=True).stdout

forms = {
  "loan-emi": {"principal": 1000000, "rate": 8.5, "tenure": 20},
  "profit-loss": {"direction": "long", "quantity": 100, "entryPrice": 50, "exitPrice": 55,
                  "entryFee": 0.1, "exitFee": 0.1, "entryFeeIsPercent": True, "exitFeeIsPercent": True, "tax": 20},
  "recurring-investment": {"monthly": 5000, "annualReturn": 12, "period": 10, "stepUp": 10},
  "position-size": {"account": 10000, "risk": 1, "riskIsPercent": True, "entry": 50, "stop": 48, "target": 56},
  "compound-interest": {"amount": 10000, "rate": 8, "period": 10, "compounding": "monthly"},
  "percentage": {"mode": "change", "x": 18, "y": 200, "subtract": False},
  "cagr": {"start": 10000, "end": 25000, "period": 5},
}
day = sh("date", "+%Y-%m-%d").strip()
offset = sh("date", "+%z").strip()
def at(hhmm):
    t = dt.datetime.strptime(f"{day} {hhmm} {offset}", "%Y-%m-%d %H:%M %z")
    return t.astimezone(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000Z")
def entry(i, tool, time, name=None):
    e = {"schema": 1, "id": f"demo-{i}", "toolId": tool, "createdAt": at(time), "form": forms[tool], "saved": name is not None}
    if name: e["name"] = name
    return e
history = [
  entry(1, "position-size", "11:48"),
  entry(2, "profit-loss", "11:20"),
  entry(3, "cagr", "10:35"),
  entry(4, "loan-emi", "09:50", "Home loan"),
  entry(5, "recurring-investment", "09:15", "Retirement plan"),
  entry(6, "compound-interest", "08:40"),
]
prefs = {"settings.theme": theme, "settings.currency": "USD", "settings.numberStyle": "us",
         "settings.decimals": "auto", "history.v1": json.dumps(history),
         **{f"form.{k}.v1": json.dumps({"schema": 1, **v}) for k, v in forms.items()}}
xml = "<?xml version='1.0' encoding='utf-8' standalone='yes' ?>\n<map>\n" + "".join(
    f'    <string name="flutter.{k}">{escape(v)}</string>\n' for k, v in prefs.items()) + "</map>\n"
sh("am", "force-stop", PKG)
with tempfile.NamedTemporaryFile("w", delete=False, suffix=".xml") as f: f.write(xml)
subprocess.run([*ADB, "push", f.name, "/data/local/tmp/prefs.xml"], check=True, capture_output=True)
sh("run-as", PKG, "mkdir", "-p", "shared_prefs")
sh("run-as", PKG, "cp", "/data/local/tmp/prefs.xml", "shared_prefs/FlutterSharedPreferences.xml")
sh("cmd", "uimode", "night", "yes" if theme == "dark" else "no")
sh("am", "start", "-W", "-n", f"{PKG}/.MainActivity")
