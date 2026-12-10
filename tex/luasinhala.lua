-- luasinhala.lua -- Sinhala phonetic (Singlish) input: romanised text to
-- Sinhala Unicode. Part of the luasinhala package.
-- Copyright (C) 2026 Dehiwalage Don Dilruwan
-- This work may be distributed and/or modified under the conditions of the
-- LaTeX Project Public License, either version 1.3c of this license or any
-- later version. The latest version of this license is in
-- https://www.latex-project.org/lppl.txt
-- This work consists of the files luasinhala.sty, luasinhala.lua and
-- luasinhala-lipsum.lua.
-- Bug reports: https://github.com/Dilru1/luasinhala/issues
--
-- Usable standalone:   texlua luasinhala.lua "mama amma"   ->  මම අම්ම

local M = {}
M.version = "0.4.1"
M.date    = "2026/12/04"

local HAL = "\u{0DCA}"   -- ්  al-lakuna (hal kirima)
local ZWJ = "\u{200D}"

---------------------------------------------------------------------------
-- Mapping tables (see doc/mapping.md)
---------------------------------------------------------------------------

-- vowel key -> { independent letter, dependent sign }
local VOWELS = {
  a   = { "අ", ""  },
  aa  = { "ආ", "ා" },
  ae  = { "ඇ", "ැ" },  A  = { "ඇ", "ැ" },
  aee = { "ඈ", "ෑ" },  AA = { "ඈ", "ෑ" },
  i   = { "ඉ", "ි" },
  ii  = { "ඊ", "ී" },
  u   = { "උ", "ු" },
  uu  = { "ඌ", "ූ" },
  e   = { "එ", "ෙ" },
  ee  = { "ඒ", "ේ" },
  ai  = { "ඓ", "ෛ" },
  o   = { "ඔ", "ො" },
  oo  = { "ඕ", "ෝ" },
  au  = { "ඖ", "ෞ" },
  R   = { "ඍ", "ෘ" },
  RR  = { "ඎ", "ෲ" },
}

local CONSONANTS = {
  -- velar
  k = "ක", K = "ඛ", kh = "ඛ", g = "ග", G = "ඝ", gh = "ඝ", Ng = "ඞ", zg = "ඟ",
  -- palatal
  ch = "ච", C = "ඡ", chh = "ඡ", j = "ජ", J = "ඣ", jh = "ඣ",
  Ny = "ඤ", GN = "ඥ", zj = "ඦ",
  -- retroflex
  t = "ට", T = "ඨ", d = "ඩ", D = "ඪ", N = "ණ", zD = "ඬ",
  -- dental
  th = "ත", Th = "ථ", dh = "ද", Dh = "ධ", n = "න", zd = "ඳ",
  -- labial
  p = "ප", P = "ඵ", ph = "ඵ", b = "බ", B = "භ", bh = "භ", m = "ම", zb = "ඹ",
  -- others
  y = "ය", r = "ර", l = "ල", L = "ළ", v = "ව", w = "ව",
  sh = "ශ", S = "ෂ", Sh = "ෂ", s = "ස", h = "හ", f = "ෆ",
}

local SIGNS = { x = "ං", H = "ඃ" }

local YA, RA = "ය", "ර"

M.vowels, M.consonants, M.signs = VOWELS, CONSONANTS, SIGNS

-- TeX commands whose first N braced arguments (and any [..] options and a
-- star before them) are copied verbatim instead of being transliterated.
-- An argument may continue on the next source line (singlishtext).
-- Add your own with \singlishprotect{<name>}{<N>} in LaTeX.
M.protected = {
  lat = 1, cite = 1, citep = 1, citet = 1, ref = 1, eqref = 1, pageref = 1,
  autoref = 1, cref = 1, Cref = 1,
  label = 1, url = 1, href = 1, includegraphics = 1, input = 1, include = 1,
  begin = 1, ["end"] = 1, textcolor = 1, color = 1, hspace = 1, vspace = 1,
  ensuremath = 1, si = 1, SI = 2, unit = 1, num = 1, qty = 2, ce = 1,
  usepackage = 1, documentclass = 1, newcommand = 2, renewcommand = 2,
}

-- Environments whose body is math: never transliterated, even across lines.
M.math_envs = {}
for _, e in ipairs({ "equation", "align", "gather", "multline", "flalign",
                     "alignat", "eqnarray", "displaymath", "math", "split",
                     "dmath" }) do
  M.math_envs[e] = true; M.math_envs[e .. "*"] = true
end

-- Environments whose body is copied as is (code listings).
M.verbatim_envs = {}
for _, e in ipairs({ "verbatim", "Verbatim", "BVerbatim", "LVerbatim",
                     "lstlisting", "minted", "comment", "alltt" }) do
  M.verbatim_envs[e] = true; M.verbatim_envs[e .. "*"] = true
end

-- How unknown letters are reported: "off", "warn" (default) or "error".
M.check = "warn"

---------------------------------------------------------------------------
-- helpers
---------------------------------------------------------------------------

local function longest(tbl, s, i, maxlen)
  for len = maxlen, 1, -1 do
    local key = s:sub(i, i + len - 1)
    if #key == len and tbl[key] then return key, tbl[key] end
  end
end

local function is_letter(c) return c:match("^[A-Za-z@]$") ~= nil end

local function pesc(s) return (s:gsub("%p", "%%%0")) end

-- position of "\end{name}" (spaces allowed before "{") at or after i
local function find_end(s, i, name)
  return s:find("\\end%s*{" .. pesc(name) .. "}", i)
end

-- the run of ASCII letters around position i (for messages)
local function word_at(s, i)
  local a, b = i, i
  while a > 1 and s:sub(a - 1, a - 1):match("%a") do a = a - 1 end
  while b < #s and s:sub(b + 1, b + 1):match("%a") do b = b + 1 end
  return s:sub(a, b)
end

---------------------------------------------------------------------------
-- the converter
---------------------------------------------------------------------------
-- The state table is kept across calls so that math, a protected argument
-- or a verbatim block may cover several source lines (used line by line by
-- the singlishtext environment):
--   math    false | "$" | "$$" | "\\(" | "\\[" | "env"
--   mathenv name of the math environment when math == "env"
--   prot    nil | { left = arguments still to copy, depth, open, close }
--   verbenv nil | name of the verbatim environment being copied

function M.new_state() return { math = false } end

-- M.check_convert returns the converted string and a list of messages about
-- the input (unknown letters, visarga before a vowel); the list may be empty.
-- M.convert returns only the string (unchanged interface since v0.1).
function M.check_convert(s, state)
  state = state or M.new_state()
  local out, msgs, i, n = {}, {}, 1, #s
  local pending = nil          -- consonant waiting for a vowel
  local reported = {}

  local function flush()       -- consonant with no vowel -> hal kirima
    if pending then out[#out + 1] = pending .. HAL; pending = nil end
  end
  local function report(msg)
    if not reported[msg] then reported[msg] = true; msgs[#msgs + 1] = msg end
  end

  while i <= n do
    local c = s:sub(i, i)

    -- ---------------------------------------------------- verbatim block
    if state.verbenv then
      local a, b = find_end(s, i, state.verbenv)
      if a then
        out[#out + 1] = s:sub(i, b); i = b + 1; state.verbenv = nil
      else
        out[#out + 1] = s:sub(i); i = n + 1
      end

    -- ---------------------------------------------------- protected argument
    elseif state.prot then
      local p = state.prot
      if p.depth > 0 then
        if c == "\\" then
          out[#out + 1] = s:sub(i, i + 1); i = i + 2
        else
          if c == p.open then p.depth = p.depth + 1
          elseif c == p.close then p.depth = p.depth - 1 end
          out[#out + 1] = c; i = i + 1
          if p.depth == 0 then
            if p.open == "{" then p.left = p.left - 1 end
            if p.left <= 0 then state.prot = nil end
          end
        end
      else                                  -- waiting for [..] or {..}
        if c == "*" or c == " " or c == "\t" then
          out[#out + 1] = c; i = i + 1
        elseif c == "[" or c == "{" then
          p.depth, p.open, p.close = 1, c, (c == "[" and "]" or "}")
          out[#out + 1] = c; i = i + 1
        else
          state.prot = nil                  -- argument missing: stop here
        end
      end

    -- ---------------------------------------------------------- math mode
    elseif state.math then
      if c == "\\" then
        if state.math == "env" and find_end(s, i, state.mathenv) == i then
          local _, b = find_end(s, i, state.mathenv)
          out[#out + 1] = s:sub(i, b); i = b + 1
          state.math, state.mathenv = false, nil
        else
          local nxt = s:sub(i + 1, i + 1)
          out[#out + 1] = c .. nxt; i = i + 2
          if (state.math == "\\(" and nxt == ")") or
             (state.math == "\\[" and nxt == "]") then state.math = false end
        end
      elseif c == "%" then
        out[#out + 1] = s:sub(i); i = n + 1
      elseif c == "$" and (state.math == "$" or state.math == "$$") then
        if state.math == "$$" and s:sub(i + 1, i + 1) == "$" then
          out[#out + 1] = "$$"; i = i + 2; state.math = false
        elseif state.math == "$" then
          out[#out + 1] = "$"; i = i + 1; state.math = false
        else out[#out + 1] = c; i = i + 1 end
      else
        out[#out + 1] = c; i = i + 1
      end

    -- ---------------------------------------------------------- TeX syntax
    elseif c == "$" then
      flush()
      if s:sub(i + 1, i + 1) == "$" then state.math = "$$"; out[#out + 1] = "$$"; i = i + 2
      else state.math = "$"; out[#out + 1] = "$"; i = i + 1 end

    elseif c == "%" then                  -- comment: copy rest verbatim
      flush(); out[#out + 1] = s:sub(i); i = n + 1

    elseif c == "\\" then
      flush()
      local nxt = s:sub(i + 1, i + 1)
      if nxt == "(" or nxt == "[" then
        state.math = "\\" .. nxt; out[#out + 1] = "\\" .. nxt; i = i + 2
      elseif is_letter(nxt) then
        local j = i + 1
        while j <= n and is_letter(s:sub(j, j)) do j = j + 1 end
        local name = s:sub(i + 1, j - 1)
        local env = (name == "begin") and s:match("^%s*{([^}]*)}", j)
        if env and (M.math_envs[env] or M.verbatim_envs[env]) then
          local _, b = s:find("^%s*{[^}]*}", j)
          out[#out + 1] = s:sub(i, b); i = b + 1
          if M.math_envs[env] then state.math, state.mathenv = "env", env
          else state.verbenv = env end
        elseif name == "verb" then          -- \verb|...| / \verb*|...|
          local k = j
          if s:sub(k, k) == "*" then k = k + 1 end
          local delim = s:sub(k, k)
          local close = delim ~= "" and s:find(delim, k + 1, true)
          local stop = close or n
          out[#out + 1] = s:sub(i, stop); i = stop + 1
        else
          out[#out + 1] = s:sub(i, j - 1); i = j
          local nargs = M.protected[name]
          if nargs and nargs > 0 then
            state.prot = { left = nargs, depth = 0 }
          end
        end
      else                                  -- control symbol: \\ \, \% ...
        out[#out + 1] = s:sub(i, i + 1); i = i + 2
      end

    -- ---------------------------------------------------------- separator
    elseif c == "|" then
      flush(); i = i + 1

    elseif c == "^" then                   -- explicit conjunct / repaya
      if pending and longest(CONSONANTS, s, i + 1, 3) then
        out[#out + 1] = pending .. HAL .. ZWJ; pending = nil
      else
        flush()
      end
      i = i + 1

    -- ---------------------------------------------------------- letters
    else
      local ck, cons = longest(CONSONANTS, s, i, 3)
      local vk, vow  = longest(VOWELS, s, i, 3)
      if ck then
        if pending then
          if (cons == YA and pending ~= RA) or (cons == RA and pending ~= RA) then
            out[#out + 1] = pending .. HAL .. ZWJ   -- yansaya / rakaransaya
          else
            out[#out + 1] = pending .. HAL
          end
        end
        pending = cons; i = i + #ck
      elseif vk then
        if pending then out[#out + 1] = pending .. vow[2]; pending = nil
        else out[#out + 1] = vow[1] end
        i = i + #vk
      elseif SIGNS[c] then
        if c == "H" and longest(VOWELS, s, i + 1, 3) then
          report(("visarga `H' before a vowel in `%s' (prints ඃ)"):format(word_at(s, i)))
        end
        if pending then out[#out + 1] = pending; pending = nil end
        out[#out + 1] = SIGNS[c]; i = i + 1
      else
        if c:match("%a") then
          report(("letter `%s' has no Sinhala mapping in `%s' (use \\lat{...} for Latin text)")
            :format(c, word_at(s, i)))
        end
        flush(); out[#out + 1] = c; i = i + 1   -- digits, punctuation, UTF-8
      end
    end
  end
  flush()
  return table.concat(out), msgs
end

function M.convert(s, state) return (M.check_convert(s, state)) end
M.convert_quiet = M.convert      -- name used by luasinhala.sty for bookmarks

---------------------------------------------------------------------------
-- Sinhala dummy text (like lipsum): pseudo-words built from syllables.
-- The text is meaningless by design. Paragraph n is always the same text,
-- on every engine and every run, so layouts are reproducible.
---------------------------------------------------------------------------

local L_CONS = { "ක","ග","ච","ජ","ට","ඩ","ණ","ත","ද","න","ප","බ","ම",
                 "ය","ර","ල","ව","ස","හ","ළ","ශ","ධ","භ","ඳ","ඹ" }
local L_SIGN = { "", "", "", "", "ා","ා","ි","ි","ු","ෙ","ේ","ී","ො","ැ","ෝ","ූ" }
local L_INIT = { "අ","ආ","ඉ","උ","එ","ඔ" }

local function lcg(seed)            -- small deterministic generator
  local state = (seed * 7919 + 104729) % 2147483647
  return function(n)                -- integer in 1..n
    state = (state * 48271) % 2147483647
    return state % n + 1
  end
end

local function lipsum_word(rnd)
  local w, syl = {}, rnd(3) + (rnd(3) == 1 and 1 or 0)   -- 1..4 syllables
  if rnd(6) == 1 then w[#w + 1] = L_INIT[rnd(#L_INIT)]; syl = syl - 1 end
  for _ = 1, math.max(syl, 1) do
    w[#w + 1] = L_CONS[rnd(#L_CONS)] .. L_SIGN[rnd(#L_SIGN)]
  end
  local r = rnd(10)                 -- common word endings
  if r <= 2 then w[#w + 1] = "න්" elseif r == 3 then w[#w + 1] = "ක්"
  elseif r == 4 then w[#w + 1] = "ය" elseif r == 5 then w[#w + 1] = "ම" end
  return table.concat(w)
end

-- Paragraphs 1..50 come from luasinhala-lipsum.lua: real Sinhala words
-- from the author's prose, shuffled into new sentences. Higher numbers wrap
-- round; the syllable generator below is only a fallback if the file is
-- missing.
local lipsum_data
local function lipsum_text()
  if lipsum_data == nil then
    local ok, d = pcall(require, "luasinhala-lipsum")
    lipsum_data = (ok and type(d) == "table" and #d > 0) and d or false
  end
  return lipsum_data
end

function M.lipsum_paragraph(n)
  local d = lipsum_text()
  if d then return d[(math.max(n, 1) - 1) % #d + 1] end
  local rnd, sentences = lcg(n), {}
  for _ = 1, 4 + rnd(4) do                     -- 5..8 sentences
    local words = {}
    for k = 1, 5 + rnd(9) do                   -- 6..14 words
      words[k] = lipsum_word(rnd)
      if k > 2 and rnd(9) == 1 then words[k] = words[k] .. "," end
    end
    words[#words] = words[#words]:gsub(",$", "")
    sentences[#sentences + 1] = table.concat(words, " ") .. "."
  end
  return table.concat(sentences, " ")
end

-- spec as in the lipsum package: "n" = paragraph n, "a-b" = paragraphs a..b
function M.lipsum(spec)
  local a, b = tostring(spec):match("^%s*(%d+)%s*%-%s*(%d+)%s*$")
  if not a then a = tostring(spec):match("^%s*(%d+)%s*$"); b = a end
  a, b = tonumber(a) or 1, tonumber(b) or 1
  local paras = {}
  for n = a, b do paras[#paras + 1] = M.lipsum_paragraph(n) end
  return paras
end

---------------------------------------------------------------------------
-- TeX interface
---------------------------------------------------------------------------

local function lineno()
  return (status and status.linenumber) or (tex and tex.inputlineno) or 0
end

local function warn(msg, line)
  texio.write_nl("term and log",
    ("Package luasinhala Warning: %s on input line %d."):format(msg, line))
  texio.write_nl("term and log", "")
end

local function raise(msg, line)
  tex.error(("Package luasinhala Error: %s (input line %d)"):format(msg, line),
    { "Wrap Latin words in \\lat{...}, or fix the spelling.",
      "Use the package option check=warn or check=off to continue." })
end

-- report messages now (warn) or as errors (error); errors raised from the
-- input callback are kept until the end of the environment
local deferred = {}
local function emit(msgs, line, can_raise)
  if M.check == "off" then return end
  for _, m in ipairs(msgs) do
    if M.check == "error" then
      if can_raise then raise(m, line)
      else deferred[#deferred + 1] = { m, line } end
    else
      warn(m, line)
    end
  end
end

local function flush_deferred()
  local d = deferred; deferred = {}
  for _, e in ipairs(d) do raise(e[1], e[2]) end
end

-- \singlish{...}: argument arrives detokenized
function M.print(s)
  local text, msgs = M.check_convert(s)
  emit(msgs, lineno(), true)
  tex.sprint(text)
end

-- \singlishprotect{name}{n}
function M.protect(name, n)
  name = name:gsub("^%s*\\", ""):gsub("%s", "")
  M.protected[name] = tonumber(n) or 1
end

-- \silipsum[spec] / \silipsum*[spec] (star: no \par, one running paragraph)
function M.print_lipsum(spec, star)
  local paras = M.lipsum(spec)
  for k, p in ipairs(paras) do
    if k > 1 then tex.sprint(star and " " or "\\par ") end
    tex.sprint(p)
  end
end

-- `singlishtext' environment: transliterate source lines until
-- \end{singlishtext}. If \end{document} is reached first, conversion stops
-- there with a warning, so a missing \end never swallows the rest.
local env_state, env_active = nil, false
local function line_filter(line)
  local stop = (not env_state.verbenv) and line:find("\\end%s*{singlishtext}")
  if stop then
    local head, tail = line:sub(1, stop - 1), line:sub(stop)
    local text, msgs = M.check_convert(head, env_state)
    emit(msgs, lineno(), false)
    M.stop_env()
    return text .. tail
  end
  if line:find("\\end%s*{document}") then
    M.stop_env()
    warn("singlishtext environment not closed before \\end{document}", lineno())
    return line
  end
  local text, msgs = M.check_convert(line, env_state)
  emit(msgs, lineno(), false)
  return text
end

function M.start_env()
  if env_active then M.stop_env() end
  env_state, env_active = M.new_state(), true
  luatexbase.add_to_callback("process_input_buffer", line_filter, "luasinhala")
end

function M.stop_env()
  env_active = false
  if luatexbase.in_callback("process_input_buffer", "luasinhala") then
    luatexbase.remove_from_callback("process_input_buffer", "luasinhala")
  end
end

-- called by \end{singlishtext}
function M.end_env()
  if env_active then M.stop_env() end   -- e.g. \end{singlishtext} from a macro
  flush_deferred()
end

---------------------------------------------------------------------------
-- command line use: texlua luasinhala.lua "text"
-- messages go to stderr
---------------------------------------------------------------------------
if arg and arg[0] and arg[0]:match("luasinhala%.lua$") and not (tex and tex.sprint) then
  local function run(line, st, ln)
    local text, msgs = M.check_convert(line, st)
    for _, m in ipairs(msgs) do io.stderr:write(("line %d: %s\n"):format(ln, m)) end
    print(text)
  end
  if #arg == 0 then
    local st, ln = M.new_state(), 0
    for line in io.lines() do ln = ln + 1; run(line, st, ln) end
  else
    run(table.concat(arg, " "), nil, 1)
  end
end

return M
