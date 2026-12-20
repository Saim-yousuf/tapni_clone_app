#!/usr/bin/env python3
"""Copy missing draw/admin l10n keys from app_en.arb into every other app_*.arb (English fallback)."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "lib" / "l10n"
EN = ROOT / "app_en.arb"
def _is_draw_or_admin_key(key: str) -> bool:
    return key.startswith("draws") or key.startswith("admin")


def main() -> None:
    en = json.loads(EN.read_text(encoding="utf-8"))
    en_keys = {
        k: v
        for k, v in en.items()
        if not k.startswith("@") and _is_draw_or_admin_key(k)
    }
    # also @metadata for those keys
    meta = {k: v for k, v in en.items() if k.startswith("@") and k[1:] in en_keys}

    for path in sorted(ROOT.glob("app_*.arb")):
        if path.name == "app_en.arb":
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        changed = False
        for k, v in en_keys.items():
            if k not in data:
                data[k] = v
                changed = True
            mk = f"@{k}"
            if mk in meta and mk not in data:
                data[mk] = meta[mk]
                changed = True
        if changed:
            path.write_text(
                json.dumps(data, ensure_ascii=False, indent=2) + "\n",
                encoding="utf-8",
            )
            print(f"updated {path.name} (+{sum(1 for k in en_keys if k in data)} keys checked)")


if __name__ == "__main__":
    main()