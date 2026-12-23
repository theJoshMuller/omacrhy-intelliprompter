"""Live test: uses synthetic text only and requires an Ollama decision server."""
import sys
from listen import covered

cfg = {"url": sys.argv[1]} if len(sys.argv) > 1 else {}
cfg["provider"] = "ollama"
points = {0: "Tickets cost $10", 1: "Parking is free"}
for phrase, expected in [("Entry costs ten dollars", [0]), ("My cat loves fish", []),
                         ("We will discuss pricing later", []), ("You can park at no cost", [1])]:
    actual = covered(cfg, phrase, points)
    assert actual == expected, (phrase, actual)
    print(phrase, actual)
assert covered(cfg, "Good morning. Open browser", {0:"Open the terminal", 1:"Open the web browser"}) == [1]

# The settings test must not touch the user's actual configuration.
import tempfile
import listen
with tempfile.TemporaryDirectory() as folder:
    listen.CONFIG = listen.Path(folder) / "settings.json"
    initial = listen.configure({"action":"load"})
    assert initial["provider"] == "" and initial["url"] == "http://127.0.0.1:11434"
    assert not listen.CONFIG.exists()
    listen.CONFIG.write_text('{"whisper":"base"}')
    job = dict(action="save", provider="ollama", model="d1-omni", url=cfg.get("url", "http://127.0.0.1:11434"))
    assert listen.configure(job).get("saved")
    saved = listen.CONFIG.read_bytes()
    assert listen.json.loads(saved)["whisper"] == "base"
    assert listen.configure(dict(job, url="file:///invalid")).get("error")
    assert saved == listen.CONFIG.read_bytes()
