"""Copy the approved research examples and D13 regression inputs, never outputs."""
import json
import re
from pathlib import Path

root = Path(__file__).resolve().parents[2]
report = (root / "docs/TRANSLATION_TTS_MODEL_RESEARCH.md").read_text(encoding="utf-8")
translations = []
speech = []
for line in report.splitlines():
    cells = [c.strip() for c in line.split("|")]
    if len(cells) > 4 and re.fullmatch(r"MT\d{2}", cells[1]):
        for direction in ("en-ko", "ko-en"):
            translations.append({"id": cells[1] + "-" + direction,
                                 "fromKorean": direction == "ko-en",
                                 "source": cells[3] if direction == "ko-en" else cells[2],
                                 "referenceDraft": cells[2] if direction == "ko-en" else cells[3],
                                 "focus": cells[4], "origin": "research-authored-reference-not-model-output"})
    if len(cells) > 3 and re.fullmatch(r"TT\d{2}", cells[1]):
        speech.append({"id": cells[1], "source": cells[2], "focus": cells[3]})
for row in json.loads((root / "flutter_app/test/fixtures/translation_regressions.json").read_text(encoding="utf-8")):
    translations.append({"id": "D13-" + row["id"], "fromKorean": row["fromKorean"],
                         "source": row["source"], "referenceDraft": row.get("reference"),
                         "focus": row.get("intent", "D13 regression"), "origin": "D13-input-only"})
for ident, en, ko, focus in [
    ("SUP01", "The total is 18,500 won for two people, not 18,500 won each.",
     "두 사람의 총액이 18,500원이지, 한 사람에 18,500원은 아니에요.", "amount, unit and negation"),
    ("SUP02", "My reservation is for November 3 at 6:30 p.m., not November 2.",
     "예약은 11월 2일이 아니라 11월 3일 오후 6시 30분이에요.", "date, time and negation"),
]:
    for direction in ("en-ko", "ko-en"):
        translations.append({"id": ident + "-" + direction, "fromKorean": direction == "ko-en",
                             "source": ko if direction == "ko-en" else en,
                             "referenceDraft": en if direction == "ko-en" else ko,
                             "focus": focus, "origin": "follow-up-authored-reference-not-model-output"})
assert len(speech) == 16 and len(translations) >= 36, (len(speech), len(translations))
(root / "model_lab/assets/corpus.json").write_text(
    json.dumps({"schemaVersion": 1, "translations": translations, "speech": speech},
               ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
print(f"Copied {len(translations)} translation inputs and {len(speech)} speech inputs; no historical output used.")
