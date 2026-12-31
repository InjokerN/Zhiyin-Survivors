# -*- coding: utf-8 -*-
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT = ROOT / "tools" / "Godot" / "Godot_v4.8-stable_win64_console.exe"
EXPORT_GD = ROOT / "tools" / "export_codex.gd"
BUILD_PY = ROOT / "tools" / "build_codex_html.py"
HTML_PATH = ROOT / "docs" / "zhiyin-codex.html"


def run_step(cmd, label):
    res = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True, encoding="utf-8", errors="replace")
    if res.returncode != 0:
        print(f"[FAIL] {label} exited {res.returncode}")
        if res.stdout:
            print(res.stdout)
        if res.stderr:
            print(res.stderr)
        sys.exit(res.returncode or 1)
    print(f"[OK] {label}")


def main():
    run_step([str(GODOT), "--headless", "--script", str(EXPORT_GD)], "Godot headless export")
    run_step([sys.executable, str(BUILD_PY)], "Build HTML codex")

    html = HTML_PATH.read_text(encoding="utf-8")
    m = re.search(r'<script id="codex-data" type="application/json">(.*?)</script>', html, re.S)
    assert m, "Missing <script id=\"codex-data\" type=\"application/json\">"
    data = json.loads(m.group(1))

    assert len(data["heroes"]) == 9, f"Expected 9 heroes, got {len(data['heroes'])}"
    assert len(data["enemies"]) == 41, f"Expected 41 enemies, got {len(data['enemies'])}"
    assert all(e.get("ai_desc", "").strip() for e in data["enemies"]), "Empty enemy ai_desc"
    assert len(data["affixes"]) == 14, f"Expected 14 affixes, got {len(data['affixes'])}"
    assert all(a.get("effect_desc", "").strip() for a in data["affixes"]), "Empty affix effect_desc"
    assert len(data["bosses"]) == 5, f"Expected 5 bosses, got {len(data['bosses'])}"
    assert len(data["stages"]) == 25, f"Expected 25 stages, got {len(data['stages'])}"
    assert len(data["weapons"]) == 60, f"Expected 60 weapons, got {len(data['weapons'])}"
    weapon_ids = {w["id"] for w in data["weapons"]}
    assert 8 not in weapon_ids and 9 not in weapon_ids, "Placeholder IDs 8/9 must be excluded"
    assert len(data["recipes"]) == 49, f"Expected 49 recipes, got {len(data['recipes'])}"
    recipes_by_w = {r["weapon_id"]: r["material_id"] for r in data["recipes"]}
    assert data["meta"]["version"] == "1.8.2", f"Expected version 1.8.2, got {data['meta']['version']}"
    assert recipes_by_w.get(111) == 134, f"Expected 111->134, got {recipes_by_w.get(111)}"
    assert recipes_by_w.get(13) == 160, f"Expected 13->160, got {recipes_by_w.get(13)}"
    assert recipes_by_w.get(19) == 156, f"Expected 19->156, got {recipes_by_w.get(19)}"
    assert recipes_by_w.get(67) == 157, f"Expected 67->157, got {recipes_by_w.get(67)}"
    assert recipes_by_w.get(43) == 87, f"Expected 43->87, got {recipes_by_w.get(43)}"
    assert len(set(recipes_by_w.values())) == len(recipes_by_w), "Duplicate recipe materials detected"
    assert len(data["accessories"]) == 102, f"Expected 102 accessories, got {len(data['accessories'])}"
    assert sum(1 for a in data["accessories"] if a["is_tradeoff"]) == 34, "Expected 34 tradeoff accessories"
    assert sum(1 for a in data["accessories"] if a["is_unique"]) == 7, "Expected 7 unique accessories"
    assert len(data["relics"]) == 18, f"Expected 18 relics, got {len(data['relics'])}"
    assert len(data["talents"]) == 86, f"Expected 86 talents, got {len(data['talents'])}"
    assert len(data["fallback_talents"]) == 3, f"Expected 3 fallback talents, got {len(data['fallback_talents'])}"
    assert len(data["synergies"]) == 5, f"Expected 5 synergies, got {len(data['synergies'])}"
    assert len(data["events"]) == 24, f"Expected 24 events, got {len(data['events'])}"
    assert len(data["bounties"]) == 6, f"Expected 6 bounties, got {len(data['bounties'])}"
    assert len(data["consumables_and_growth"]["rare_supplies"]) == 3, "Expected 3 rare supplies"

    # Ground-truth audit assertions for enemies, affixes, and weapon unlock costs
    enemies_by_id = {e["id"]: e for e in data["enemies"]}
    affixes_by_enum = {a["enum_name"]: a for a in data["affixes"]}
    assert "抛射" in enemies_by_id[10]["ai_desc"] or "假篮球" in enemies_by_id[10]["ai_desc"], "SHOOTER AI mismatch"
    assert "减速" in enemies_by_id[16]["ai_desc"] and "连串密集弹幕" not in enemies_by_id[16]["ai_desc"], "SPAMMER AI mismatch"
    assert "冲刺" in enemies_by_id[28]["ai_desc"] or "冲锋" in enemies_by_id[28]["ai_desc"], "CLICKBAIT AI mismatch"
    assert "分裂" in enemies_by_id[32]["ai_desc"], "CLONE_BOT AI mismatch"
    assert "玉米" in enemies_by_id[37]["ai_desc"], "PAYWALL_SHARK AI mismatch"
    assert "3 发" in affixes_by_enum["MIRROR"]["effect_desc"] or "扇形" in affixes_by_enum["MIRROR"]["effect_desc"], "MIRROR affix mismatch"
    assert "12 玉米" in affixes_by_enum["MAGNETIC"]["effect_desc"], "MAGNETIC affix mismatch"
    unlocked_cost_weapons = [w for w in data["weapons"] if w.get("unlock_cost", 0) > 0]
    assert len(unlocked_cost_weapons) == 4, f"Expected 4 feather-locked weapons, got {len(unlocked_cost_weapons)}"
    assert "顶流觉醒" in html and "摆 Pose" in html and "出道考核" in html, "Missing key system sections in HTML"

    tiers = data["hype_system"]["tiers"]
    assert tiers[1]["corn_bonus_pct"] == 25, "Tier 1 corn bonus must be +25%"
    assert tiers[2]["corn_bonus_pct"] == 55, "Tier 2 corn bonus must be +55%"
    assert data["hype_system"]["spot_heat_per_sec"] == 10.0, "Spotlight heat/s must be 10"
    assert data["meta"]["base_global_damage_pct"] == 100, "base_global_damage_pct must be 100"
    assert "weapon_damage_scale" not in data["meta"], "weapon_damage_scale must be removed"
    for w in data["weapons"]:
        assert "scaled_damage" not in w and "actual_start_damage" not in w, f"Deprecated damage fields on {w['name']}"
    bball = next(w for w in data["weapons"] if w["name"] == "中分铁篮球")
    assert bball["damage"] == [12, 16, 22], f"Expected 中分铁篮球 damage [12,16,22], got {bball['damage']}"
    stagehand = next(h for h in data["heroes"] if h["name"] == "铁盾场务鸡")
    assert stagehand["base_def"] == 4, "铁盾场务鸡 DEF must be 4"
    king = next(b for b in data["bosses"] if b["name"] == "黑金黑粉王")
    assert king["hp"] == 14500, "黑金黑粉王 HP must be 14500"
    print("[OK] All JSON schema & ground-truth assertions passed")

    js_scripts = re.findall(r'<script(?![^>]*application/json)[^>]*>(.*?)</script>', html, re.S)
    assert js_scripts, "No inline JS script blocks found"
    for i, js in enumerate(js_scripts):
        with tempfile.NamedTemporaryFile("w", suffix=".js", encoding="utf-8", delete=False) as tf:
            tf.write(js)
            tmp_path = Path(tf.name)
        try:
            run_step(["node", "--check", str(tmp_path)], f"node --check inline script #{i + 1}")
        finally:
            tmp_path.unlink(missing_ok=True)

    print("[PASS] verify_codex.py completed successfully")


if __name__ == "__main__":
    main()
