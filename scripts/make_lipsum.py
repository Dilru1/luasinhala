# Build Sinhala dummy paragraphs (like lipsum) from the user's own book text.
# Bigram chain over generic sentences; topical (astronomy) sentences dropped.
import re, sys, glob, random
src = sys.argv[1]; out = sys.argv[2]
text = ""
for f in sorted(glob.glob(src + "/*.tex")):
    t = open(f, encoding="utf8").read()
    text += " ".join(re.findall(r"\\begin\{singlishtext\}(.*?)\\end\{singlishtext\}", t, re.S)) + " "
text = re.sub(r"%.*", " ", text)
text = re.sub(r"\\term\{[^}]*\}\{([^}]*)\}", r"\1", text)
text = re.sub(r"\\(lat|ref|eqref|cite|label|index|footnote)\{[^}]*\}", " ", text)
text = re.sub(r"\$[^$]*\$", " ", text)
text = re.sub(r"\\[a-zA-Z]+\*?", " ", text)
text = re.sub(r"\([^)]*\)", " ", text)
text = text.replace("{", " ").replace("}", " ").replace("\"", " ").replace("~", " ")
sents = re.split(r"[.!?:;]+", text)
topical = ["විශ්ව","තාරකා","මන්දාකිණි","මන්දාකිනි","හයිඩ්‍රජන්","හීලියම්","ෆෝටෝන","ඉලෙක්ට්‍රෝන",
 "ප්‍රෝටෝන","නියුට්‍රෝන","ගුරුත්ව","පදාර්ථ","න්‍යෂ්ටි","බිලියන","මිලියන","ප්ලාස්මා","කෘෂ්ණ",
 "ක්ෂීර","දුරේක්ෂ","පිපිරුම","නිහාරිකා","කෙල්වින්","ක්වාර්ක","මූලද්‍රව්‍ය","මූලධ්‍රව්‍ය","පරමාණු"]
good = []
for s in sents:
    w = s.split()
    w = [x.strip(",'`") for x in w]
    w = [x for x in w if x and re.fullmatch(r"[\u0D80-\u0DFF\u200D]+,?", x)]
    if len(w) < 5: continue
    if any(t in x for x in w for t in topical): continue
    good.append(w)
print(len(good), "sentences", sum(map(len, good)), "words", file=sys.stderr)
from collections import Counter
nxt = {}; starts = []
endc = Counter(w[-1] for w in good)
ends = {e for e, c in endc.items() if c >= 3}
bad_start = {"හි","ය","ද","ක්","යි","වල","ට","නම්","සහ","හා"}
for w in good:
    if w[0] not in bad_start: starts.append(w[0])
    for a, b in zip(w, w[1:]): nxt.setdefault(a, []).append(b)
rnd = random.Random(1729)
def sentence():
    for _ in range(200):
        w = [rnd.choice(starts)]
        L = rnd.randint(8, 15)
        while len(w) < 30:
            if len(w) >= L and w[-1] in ends: break
            c = [x for x in nxt.get(w[-1], []) if x != w[-1] and x not in w[-3:]]
            if not c: break
            w.append(rnd.choice(c))
        if w[-1] in ends and 6 <= len(w) <= 22: return " ".join(w) + "."
    return None
paras = []
for n in range(50):
    k = rnd.randint(5, 8)
    paras.append(" ".join(sentence() for _ in range(k)))
with open(out, "w", encoding="utf8") as f:
    f.write("-- luasinhala-lipsum.lua: Sinhala dummy text for \\silipsum.\n")
    f.write("-- Built from the author's own Sinhala prose by scripts/make_lipsum.py:\n")
    f.write("-- real words, shuffled into new sentences, so it reads like Sinhala\n")
    f.write("-- but says nothing. Part of luasinhala (LPPL 1.3c).\n")
    f.write("return {\n")
    for p in paras: f.write("  [[" + p + "]],\n")
    f.write("}\n")
