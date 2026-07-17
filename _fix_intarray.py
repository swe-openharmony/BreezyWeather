import json, sys
from pathlib import Path
p = Path(sys.argv[1])
data = json.loads(p.read_text(encoding="utf-8"))
for item in data.get("intarray", []):
    v = item.get("value")
    if isinstance(v, list) and v and isinstance(v[0], dict):
        item["value"] = [int(x.get("value", 0)) for x in v]
p.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print("fixed", p)
