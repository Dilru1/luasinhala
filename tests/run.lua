-- texlua tests/run.lua   (run from the repository root)
package.path = "tex/?.lua;" .. package.path
local singlish = require("luasinhala")

local function hex(s)
  local t = {}
  for _, c in utf8.codes(s) do t[#t + 1] = string.format("%04X", c) end
  return table.concat(t, " ")
end

local pass, fail = 0, 0
for line in io.lines("tests/words.tsv") do
  if line ~= "" and not line:match("^#") then
    local input, expected = line:match("^(.-)\t(.*)$")
    local got = singlish.convert(input)
    if got == expected then pass = pass + 1
    else
      fail = fail + 1
      print(("FAIL  %-24s expected %s\n      %-24s got      %s\n      [%s] vs [%s]")
        :format(input, expected, "", got, hex(expected), hex(got)))
    end
  end
end
-- multi-line input (singlishtext): one state carried across lines
local multiline = {
  { "protected argument across lines",
    { "mama \\lat{foreground", "avoidance} oyaa" },
    { "මම \\lat{foreground", "avoidance} ඔයා" } },
  { "\\term protected via M.protected, second argument converted",
    { "\\term{Milky", "Way}{kSiira", "paThaya}" },
    { "\\term{Milky", "Way}{ක්ෂීර", "පථය}" }, { term = 1 } },
  { "math environment across lines",
    { "\\begin{equation}", "x = a + b", "\\end{equation} mama" },
    { "\\begin{equation}", "x = a + b", "\\end{equation} මම" } },
  { "verbatim across lines",
    { "\\begin{verbatim}", "import numpy as np", "\\end{verbatim} mama" },
    { "\\begin{verbatim}", "import numpy as np", "\\end{verbatim} මම" } },
  { "lstlisting with options",
    { "\\begin{lstlisting}[language=Python]", "x = 1", "\\end{lstlisting}" },
    { "\\begin{lstlisting}[language=Python]", "x = 1", "\\end{lstlisting}" } },
  { "display math across lines",
    { "\\[ a", "+ b \\] mama" }, { "\\[ a", "+ b \\] මම" } },
  { "argument on the next line", { "\\cite", "{key} mama" }, { "\\cite", "{key} මම" } },
}
for _, t in ipairs(multiline) do
  local name, lines, want, prot = t[1], t[2], t[3], t[4]
  for k, v in pairs(prot or {}) do singlish.protected[k] = v end
  local st, ok = singlish.new_state(), true
  for k, l in ipairs(lines) do
    local got = singlish.convert(l, st)
    if got ~= want[k] then
      ok = false
      print(("FAIL  %s, line %d\n      expected %s\n      got      %s"):format(name, k, want[k], got))
    end
  end
  for k in pairs(prot or {}) do singlish.protected[k] = nil end
  if ok then pass = pass + 1 else fail = fail + 1 end
end

-- messages about suspicious input
local checks = {
  { "prasHana", "visarga" }, { "avoidance", "`c'" }, { "baeziNu", "`z'" },
  { "dhuHkha", nil }, { "\\lat{quick} mama", nil }, { "$q$", nil },
  { "\\verb|q|", nil }, { "% q", nil },
}
for _, t in ipairs(checks) do
  local _, msgs = singlish.check_convert(t[1])
  local joined = table.concat(msgs, " | ")
  local ok = (t[2] == nil and #msgs == 0) or (t[2] and joined:find(t[2], 1, true))
  if ok then pass = pass + 1
  else fail = fail + 1; print(("FAIL  check %s: got [%s]"):format(t[1], joined)) end
end

-- dummy text must be deterministic and pure Sinhala
local p1, p1b = singlish.lipsum_paragraph(1), singlish.lipsum_paragraph(1)
if p1 == p1b and not p1:find("[A-Za-z]") and #singlish.lipsum("2-4") == 3 then
  pass = pass + 1
else
  fail = fail + 1; print("FAIL  lipsum determinism / content")
end
print(("%d passed, %d failed"):format(pass, fail))
os.exit(fail == 0 and 0 or 1)
