"""Makes Tempsens-Platform.zip: everything another Windows PC needs. Safe to run while the platform is open."""
import os
import sqlite3
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
OUT = ROOT / "Tempsens-Platform.zip"
SKIP = {".venv", "node_modules", ".next", ".pytest_cache", "__pycache__", ".claude", ".git"}  # rebuilt on the new PC, or not needed

with tempfile.TemporaryDirectory() as tmp:
    copy = Path(tmp) / "platform.db"
    src, dst = sqlite3.connect(ROOT / "backend/data/platform.db"), sqlite3.connect(copy)
    src.backup(dst)  # a complete copy, including changes not yet written to the main file
    src.close(), dst.close()
    with zipfile.ZipFile(OUT, "w", zipfile.ZIP_DEFLATED, compresslevel=3) as z:
        for folder, dirs, files in os.walk(ROOT):
            dirs[:] = [d for d in dirs if d not in SKIP]
            for f in files:
                p = Path(folder) / f
                if p == OUT or f.startswith("platform.db") or f == ".env":  # .env can hold private keys
                    continue
                z.write(p, Path("Tempsens-Platform") / p.relative_to(ROOT))
        z.write(copy, "Tempsens-Platform/backend/data/platform.db")
print(f"{OUT}  {OUT.stat().st_size / 1e6:.0f} MB")
