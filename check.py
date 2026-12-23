"""Live test: uses synthetic text only and requires an Ollama decision server."""
import sys
from listen import covered

cfg = {"url": sys.argv[1]} if len(sys.argv) > 1 else {}
points = {0: "Tickets cost $10", 1: "Parking is free"}
for phrase, expected in [("Entry costs ten dollars", [0]), ("My cat loves fish", []),
                         ("We will discuss pricing later", []), ("You can park at no cost", [1])]:
    actual = covered(cfg, phrase, points)
    assert actual == expected, (phrase, actual)
    print(phrase, actual)
assert covered(cfg, "Good morning. Open browser", {0:"Open the terminal", 1:"Open the web browser"}) == [1]
