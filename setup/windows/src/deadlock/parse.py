#!/usr/bin/env python3
"""
kvdiff.py - lint and compare Valve KeyValues files (gameinfo.gi, etc.)

    python kvdiff.py A.gi                       lint one file
    python kvdiff.py A.gi B.gi                  lint both, then diff A against B
    python kvdiff.py A.gi B.gi --section GameInfo/ConVars
    python kvdiff.py A.gi B.gi --only added
    python kvdiff.py A.gi --cvars convars.txt   also check names/ranges against a cvar dump

DIFF (A = first file, B = second file)
  added = only in B, removed = only in A, changed = in both with different values.
  * The whole tree is parsed and keys are compared by full path. Order never
    matters and key case is ignored.
  * Values are normalized: true == "true" == 1 == "1", false == "false" == 0,
    and numbers compare as numbers ("1.0" == 1, ".5" == "0.50").
  * A key repeated in one block keeps all its values (compared as a set).

LINT  (use --no-lint to skip, --lint-level error|warn|info to filter)
  ERROR  a single '/' (only '//' starts a comment), characters that cannot be in
         a key, smart quotes / non-breaking spaces, '/*' comments, broken braces
  WARN   several tokens on one line (comment missing '//'), unterminated-looking
         quotes, malformed numbers ("1,5"), boolean typos ("ture"), prose in a
         value, conflicting duplicate keys in ConVars, key used as value and block
  INFO   identical duplicates, keys that differ only in case, empty blocks
  With --cvars FILE (a cvar dump, one "name default (flags)" per entry):
  WARN   unknown cvar (with "did you mean"), gameinfo_cannot_override, out of range
  INFO   cheat / replicated flags

Exit code: 0 = ok, 1 = differences found, 2 = lint errors or a parse error.
"""

import argparse
import difflib
import os
import re
import sys
from collections import Counter, namedtuple
from decimal import Decimal, InvalidOperation

OPEN, CLOSE, STR = "open", "close", "str"
ERROR, WARN, INFO = 0, 1, 2
SEV_NAME = {ERROR: "ERROR", WARN: "WARN ", INFO: "INFO "}

Issue = namedtuple("Issue", "sev line where msg")


class ParseError(Exception):
    def __init__(self, line, msg):
        super().__init__(f"line {line}: {msg}")
        self.line = line
        self.msg = msg


# ----------------------------------------------------------------------
#  Text-level scan (before tokenizing): characters that silently break things
# ----------------------------------------------------------------------
BAD_CHARS = {
    "\u2018": "curly single quote",
    "\u2019": "curly single quote",
    "\u201c": "curly double quote",
    "\u201d": "curly double quote",
    "\u00a0": "non-breaking space",
    "\u200b": "zero-width space",
    "\u200c": "zero-width non-joiner",
    "\u200d": "zero-width joiner",
    "\ufeff": "zero-width no-break space (BOM)",
    "\u2013": "en dash",
    "\u2014": "em dash",
    "\u2212": "unicode minus sign",
    "\ufffd": "undecodable byte (file is not valid UTF-8)",
}


def scan_text(text, issues):
    for ln, raw in enumerate(text.split("\n"), 1):
        in_quote = False
        open_col = 0
        seen = set()
        i = 0
        while i < len(raw):
            ch = raw[i]
            if ch == '"':
                in_quote = not in_quote
                if in_quote:
                    open_col = i + 1
            elif not in_quote and raw.startswith("//", i):
                break  # rest of the line is a comment
            elif not in_quote and raw.startswith("/*", i):
                issues.append(Issue(ERROR, ln, "",
                                    "'/*' is not a comment in KeyValues; "
                                    "start every comment line with '//'"))
                break
            elif ord(ch) > 127 and ch not in seen:
                seen.add(ch)
                name = BAD_CHARS.get(ch)
                if name:
                    issues.append(Issue(ERROR, ln, "",
                                        f"{name} (U+{ord(ch):04X}) at column {i + 1}; "
                                        "KeyValues only understands plain ASCII quotes and spaces"))
                else:
                    issues.append(Issue(WARN, ln, "",
                                        f"non-ASCII character {ch!r} (U+{ord(ch):04X}) "
                                        f"at column {i + 1} outside a comment"))
            i += 1
        if in_quote:
            issues.append(Issue(ERROR, ln, "",
                                f"unmatched double quote: the quote at column {open_col} "
                                "is never closed on this line"))


# ----------------------------------------------------------------------
#  Tokenizer
# ----------------------------------------------------------------------
CONDITIONAL = re.compile(r"^\[.*\]$")


def tokenize(text, issues):
    """Return a list of (kind, text, line, quoted)."""
    tokens = []
    i, n, line = 0, len(text), 1

    while i < n:
        c = text[i]

        if c == "\n":
            line += 1
            i += 1
        elif c.isspace():
            i += 1
        elif text.startswith("//", i):
            end = text.find("\n", i)
            i = n if end == -1 else end
        elif c == "{":
            tokens.append((OPEN, "{", line, False))
            i += 1
        elif c == "}":
            tokens.append((CLOSE, "}", line, False))
            i += 1
        elif c == '"':
            end = text.find('"', i + 1)
            nl = text.find("\n", i + 1)
            if end == -1 or (nl != -1 and nl < end):
                # Unclosed quote: end the string at the end of the line so one bad
                # line cannot swallow the rest of the file (scan_text reports it).
                stop = n if nl == -1 else nl
                tokens.append((STR, text[i + 1:stop].rstrip("\r"), line, True))
                i = stop
            else:
                tokens.append((STR, text[i + 1:end], line, True))
                i = end + 1
        else:
            j = i
            while j < n and not text[j].isspace() and text[j] not in '"{}':
                j += 1
            tokens.append((STR, text[i:j], line, False))
            i = j

    return tokens


def check_braces(tokens, issues):
    """Report every unmatched '{' and '}' (not just the first one)."""
    stack = []
    for idx, (kind, text, line, quoted) in enumerate(tokens):
        if kind == OPEN:
            name = tokens[idx - 1][1] if idx > 0 and tokens[idx - 1][0] == STR else ""
            stack.append((name, line))
        elif kind == CLOSE:
            if stack:
                stack.pop()
            else:
                issues.append(Issue(ERROR, line, "",
                                    "unmatched '}': there is no open block to close"))
    for name, line in stack:
        label = f"block '{name}'" if name else "a block"
        issues.append(Issue(ERROR, line, "",
                            f"unmatched '{{': {label} opened here is never closed"))


def prepare_tokens(tokens, issues):
    """
    A line should hold one key + one value. Extra tokens are usually a comment that
    lost its '//'. Report them, and drop them so one bad line does not shift the
    key/value pairing of every line after it.
    """
    by_line = {}
    for idx, (kind, text, line, quoted) in enumerate(tokens):
        by_line.setdefault(line, []).append(idx)

    drop = set()
    for line, idxs in sorted(by_line.items()):
        if any(tokens[i][0] in (OPEN, CLOSE) for i in idxs):
            continue
        real = [i for i in idxs if tokens[i][3] or not CONDITIONAL.match(tokens[i][1])]
        if len(real) <= 2:
            continue
        preview = " ".join(tokens[i][1] for i in real)[:70]
        if len(real) % 2 == 0 and all(tokens[i][3] for i in real):
            issues.append(Issue(INFO, line, "",
                                f"{len(real) // 2} key/value pairs on one line: '{preview}'"))
            continue
        drop.update(real[2:])
        issues.append(Issue(WARN, line, "",
                            f"{len(real)} tokens on one line (expected key + value): "
                            f"'{preview}'. Is a '//' missing before a comment? "
                            "The extra tokens are ignored in this report"))
    return [t for i, t in enumerate(tokens) if i not in drop]


# ----------------------------------------------------------------------
#  Parser
# ----------------------------------------------------------------------
class Entry:
    def __init__(self, key, line, key_quoted):
        self.key = key
        self.line = line
        self.key_quoted = key_quoted
        self.value = None          # str for key/value pairs
        self.value_quoted = False
        self.children = None       # list of Entry for blocks


def parse(tokens):
    pos = 0

    def skip_conditionals():
        nonlocal pos
        while (pos < len(tokens) and tokens[pos][0] == STR
               and not tokens[pos][3] and CONDITIONAL.match(tokens[pos][1])):
            pos += 1

    def parse_block(depth, name, open_line):
        nonlocal pos
        entries = []
        while pos < len(tokens):
            kind, text, line, quoted = tokens[pos]

            if kind == CLOSE:
                if depth == 0:
                    raise ParseError(line, "unexpected '}' (no block is open here)")
                pos += 1
                return entries
            if kind == OPEN:
                raise ParseError(line, "'{' without a key before it")

            entry = Entry(text, line, quoted)
            pos += 1
            if pos >= len(tokens):
                raise ParseError(line, f"key '{text}' has no value (end of file)")

            nkind, ntext, nline, nquoted = tokens[pos]
            if nkind == OPEN:
                pos += 1
                entry.children = parse_block(depth + 1, text, nline)
            elif nkind == STR:
                pos += 1
                entry.value = ntext
                entry.value_quoted = nquoted
            else:
                raise ParseError(nline, f"key '{text}' (line {line}) has no value, "
                                        "found '}' instead; check earlier lines for text "
                                        "that is missing its '//'")
            entries.append(entry)
            skip_conditionals()

        if depth > 0:
            raise ParseError(open_line, f"block '{name}' opened here is never closed "
                                        "(missing '}')")
        return entries

    return parse_block(0, "", 1)


# ----------------------------------------------------------------------
#  Flatten the tree into path -> values (used by the diff)
# ----------------------------------------------------------------------
class Flat:
    def __init__(self):
        self.leaves = {}   # path (tuple, lowercase) -> [raw values]
        self.blocks = {}   # path (tuple, lowercase) -> True
        self.disp = {}     # path (tuple, lowercase) -> tuple of original-case keys


def flatten(entries, flat=None, path=(), dpath=()):
    if flat is None:
        flat = Flat()
    for e in entries:
        p = path + (e.key.lower(),)
        d = dpath + (e.key,)
        flat.disp.setdefault(p, d)
        if e.children is not None:
            flat.blocks[p] = True
            flatten(e.children, flat, p, d)
        else:
            flat.leaves.setdefault(p, []).append(e.value)
    return flat


# ----------------------------------------------------------------------
#  Value normalization
# ----------------------------------------------------------------------
def norm(value):
    s = value.strip()
    low = s.lower()
    if low == "true":
        return ("n", Decimal(1))
    if low == "false":
        return ("n", Decimal(0))
    try:
        d = Decimal(s)
    except InvalidOperation:
        return ("s", s)
    if not d.is_finite():
        return ("s", low)
    return ("n", d)


def norm_set(values):
    return {norm(v) for v in values}


# ----------------------------------------------------------------------
#  Cvar dump (optional)
# ----------------------------------------------------------------------
CvarInfo = namedtuple("CvarInfo", "default flags vmin vmax")
DUMP_LINE = re.compile(r"^(\S+) (.*?)(?: \((.*)\))?$")
NUM = r"(-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?)"


def load_dump(path):
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            lines = f.read().split("\n")
    except OSError as e:
        print(f"error: cannot read cvar dump {path}: {e}", file=sys.stderr)
        sys.exit(2)

    dump = {}
    for i, raw in enumerate(lines[:-1]):
        if not raw or raw[0].isspace() or not lines[i + 1].startswith("\t"):
            continue
        m = DUMP_LINE.match(raw)
        if not m:
            continue
        name, default, flagtext = m.group(1), m.group(2), m.group(3) or ""
        vmin = re.search(r"min:\s*" + NUM, flagtext)
        vmax = re.search(r"max:\s*" + NUM, flagtext)
        flags = set(re.findall(r"[a-z_]+", re.sub(r"(min|max):\s*\S+", "", flagtext)))
        dump[name.lower()] = CvarInfo(
            default, flags,
            Decimal(vmin.group(1)) if vmin else None,
            Decimal(vmax.group(1)) if vmax else None)
    return dump


# ----------------------------------------------------------------------
#  Lint
# ----------------------------------------------------------------------
KEY_CONVAR = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
KEY_GENERAL = re.compile(r"^(?:[A-Za-z0-9_][A-Za-z0-9_.\-]*|[#$][A-Za-z0-9_]+)$")
LOOKS_NUMERIC = re.compile(r"^[+-]?[\d.,]*\d[\d.,]*$")
BOOL_TYPOS = {"ture", "flase", "treu", "fasle", "tru", "fals", "ttrue", "ffalse"}
PROSE = re.compile(r"[A-Za-z]{2,}\s+[A-Za-z]{2,}\s+[A-Za-z]{2,}")
COMMENT_LIKE = set("|:,;()'=<>!?*@%^&~`\\")
CVAR_PREFIX = re.compile(
    r"^(r|cl|sv|sc|lb|snd|citadel|mat|ai|csm|fx|net|panorama|phys|rope|violence|voice|audio|"
    r"ik|engine|fps|cq|nav|cam|dsp|tv|v8|vis|wind|rtx|sparseshadowtree|particle|animgraph|"
    r"cloth|enable|skeleton|ragdoll)_", re.I)


def key_hint(key):
    if key[:1] in "#;%" or key.startswith("--"):
        return "; KeyValues comments are '//' only"
    if key.endswith((":", "=")) or "=" in key:
        return "; KeyValues has no ':' or '=', write: key \"value\""
    if any(c in COMMENT_LIKE or c.isspace() for c in key):
        return "; this looks like comment text that is missing its '//'"
    return ""


def key_problem(key, in_convars):
    """Return (severity, message) if the key is not a valid key, else None."""
    if key == "":
        return ERROR, "empty key"
    if key.startswith("/"):
        if key.startswith("//"):
            return ERROR, (f"key '{key}' starts with '//' inside quotes; "
                           "it is not treated as a comment there")
        return ERROR, (f"key '{key}' starts with a single '/'. Only '//' starts a comment, "
                       "so this line is read as a key and the cvar is NOT set")
    pattern = KEY_CONVAR if in_convars else KEY_GENERAL
    if pattern.match(key):
        if in_convars and key.isdigit():
            return WARN, f"key '{key}' is only digits"
        return None
    bad = sorted({c for c in key if not (c.isalnum() or c in "_.-") or ord(c) > 127})
    shown = " ".join(repr(c) for c in bad) if bad else "(unexpected format)"
    sev = ERROR if in_convars else WARN
    return sev, f"invalid character(s) {shown} in key '{key}'{key_hint(key)}"


def value_problems(value, in_convars):
    out = []
    v = value
    if v != v.strip():
        out.append((WARN, f"value {value!r} has leading/trailing whitespace inside the quotes"))
    s = v.strip()
    if " //" in v or v.startswith("//"):
        out.append((WARN, f"value {value!r} contains '//'; the closing quote may be after a comment"))
    if LOOKS_NUMERIC.match(s) and norm(s)[0] == "s":
        out.append((WARN, f"value {value!r} looks like a number but is malformed (comma or extra dot?)"))
    elif s.lower() in BOOL_TYPOS:
        out.append((WARN, f"value {value!r} looks like a misspelled true/false"))
    if in_convars and PROSE.search(s):
        out.append((WARN, f"value {value!r} reads like prose; comment text may be missing its '//'"))
    return out


def lint_tree(entries, issues, dump, all_dups):
    seen = {}         # path -> [(line, value, key, where)]
    kinds = {}        # path -> {"leaf", "block"}
    block_defs = {}   # path -> [(line, where)]
    dump_names = list(dump) if dump else []

    def walk(items, path, dpath):
        in_convars = "convars" in path
        direct_convar = bool(path) and path[-1] == "convars"
        for e in items:
            p = path + (e.key.lower(),)
            d = dpath + (e.key,)
            where = "/".join(d)

            prob = key_problem(e.key, in_convars)
            if prob:
                issues.append(Issue(prob[0], e.line, where, prob[1]))

            if e.children is not None:
                kinds.setdefault(p, set()).add("block")
                block_defs.setdefault(p, []).append((e.line, where))
                if not e.children:
                    issues.append(Issue(INFO, e.line, where, "empty block"))
                walk(e.children, p, d)
                continue

            kinds.setdefault(p, set()).add("leaf")
            seen.setdefault(p, []).append((e.line, e.value, e.key, where))
            for sev, msg in value_problems(e.value, in_convars):
                issues.append(Issue(sev, e.line, where, msg))

            if dump and not prob:
                if direct_convar:
                    check_cvar(e, where, dump, dump_names, issues)
                elif (not in_convars and CVAR_PREFIX.match(e.key)
                      and e.key.lower() in dump):
                    issues.append(Issue(WARN, e.line, where,
                                        "looks like a cvar but sits outside the ConVars block"))

    walk(entries, (), ())

    if len(entries) != 1 or entries[0].key.lower() != "gameinfo":
        names = ", ".join(e.key for e in entries) or "nothing"
        issues.append(Issue(WARN, entries[0].line if entries else 1, "",
                            f"expected a single top-level 'GameInfo' block, found: {names}"))

    for p, defs in block_defs.items():
        if len(defs) > 1:
            lines = ", ".join(str(ln) for ln, _ in defs)
            issues.append(Issue(WARN, defs[-1][0], defs[0][1],
                                f"block is defined {len(defs)} times (lines {lines}); "
                                "check for a stray '}' or a copy-paste"))
        if p[-1] == "convars" and p[:-1] != ("gameinfo",):
            issues.append(Issue(WARN, defs[0][0], defs[0][1],
                                "ConVars block is not directly under GameInfo"))

    for p, k in kinds.items():
        if len(k) > 1:
            line = seen[p][0][0] if p in seen else 1
            issues.append(Issue(WARN, line, seen[p][0][3] if p in seen else "/".join(p),
                                "same key is used both as a value and as a block"))

    for p, items in seen.items():
        if len(items) < 2:
            continue
        if not (all_dups or "convars" in p):
            continue
        where = items[0][3]
        listing = ", ".join(f"line {ln} = \"{val}\"" for ln, val, _, _ in items)
        last_line = items[-1][0]
        if len(norm_set([it[1] for it in items])) > 1:
            issues.append(Issue(WARN, last_line, where,
                                f"set {len(items)} times with different values ({listing}); "
                                "the last one probably wins"))
        else:
            issues.append(Issue(INFO, last_line, where,
                                f"repeated {len(items)} times with the same value ({listing})"))
        if len({it[2] for it in items}) > 1:
            issues.append(Issue(INFO, last_line, where, "repeated with different letter case"))


def check_cvar(e, where, dump, dump_names, issues):
    info = dump.get(e.key.lower())
    if info is None:
        close = difflib.get_close_matches(e.key.lower(), dump_names, n=1, cutoff=0.88)
        hint = f"; did you mean '{close[0]}'?" if close else ""
        issues.append(Issue(WARN, e.line, where,
                            "not in the cvar dump (removed, hidden or misspelled)" + hint))
        return
    if "gameinfo_cannot_override" in info.flags:
        issues.append(Issue(WARN, e.line, where,
                            "flagged gameinfo_cannot_override; the line is probably ignored"))
    if "cheat" in info.flags:
        issues.append(Issue(INFO, e.line, where, "cheat-flagged cvar; may be ignored online"))
    if "replicated" in info.flags:
        issues.append(Issue(INFO, e.line, where,
                            "replicated cvar; the server's value likely overrides yours online"))

    kind, num = norm(e.value)
    default_kind = norm(info.default)[0] if info.default.strip() else None
    if e.value.strip() == "" and default_kind == "n":
        issues.append(Issue(WARN, e.line, where,
                            f"empty value, but this cvar takes a number or true/false "
                            f"(default {info.default})"))
    elif kind == "s" and default_kind == "n":
        issues.append(Issue(WARN, e.line, where,
                            f"value '{e.value}' is text, but this cvar takes a number or "
                            f"true/false (default {info.default})"))
    if kind == "n":
        if info.vmin is not None and num < info.vmin:
            issues.append(Issue(WARN, e.line, where, f"{e.value} is below the minimum ({info.vmin})"))
        if info.vmax is not None and num > info.vmax:
            issues.append(Issue(WARN, e.line, where, f"{e.value} is above the maximum ({info.vmax})"))


# ----------------------------------------------------------------------
#  Diff
# ----------------------------------------------------------------------
def under(path, prefix):
    return path[:len(prefix)] == prefix


def top_level(paths):
    return sorted(p for p in paths if p[:-1] not in paths)


def compare(a, b, prefix):
    keep = lambda p: under(p, prefix)

    a_paths = {p for p in a.leaves if keep(p)}
    b_paths = {p for p in b.leaves if keep(p)}

    added = sorted(b_paths - a_paths)
    removed = sorted(a_paths - b_paths)

    changed, equivalent = [], []
    for p in sorted(a_paths & b_paths):
        va, vb = a.leaves[p], b.leaves[p]
        if norm_set(va) != norm_set(vb):
            changed.append(p)
        elif set(va) != set(vb):
            equivalent.append(p)

    a_blocks = {p for p in a.blocks if keep(p)}
    b_blocks = {p for p in b.blocks if keep(p)}
    return (added, removed, changed, equivalent,
            top_level(b_blocks - a_blocks), top_level(a_blocks - b_blocks))


# ----------------------------------------------------------------------
#  Output
# ----------------------------------------------------------------------
NAMES = {"A": "A", "B": "B"}


def tag(label):
    """'A (gameinfo.gi)' - the label always carries the file name."""
    return f"{label} ({NAMES[label]})"


class Style:
    def __init__(self, on):
        self.on = on

    def paint(self, code, text):
        return f"\033[{code}m{text}\033[0m" if self.on else text

    def green(self, t):  return self.paint("32", t)
    def red(self, t):    return self.paint("31", t)
    def yellow(self, t): return self.paint("33", t)
    def dim(self, t):    return self.paint("2", t)
    def bold(self, t):   return self.paint("1", t)


def fmt_values(vals):
    quoted = [f'"{v}"' for v in vals]
    return quoted[0] if len(quoted) == 1 else "[" + ", ".join(quoted) + "]"


def show_path(flat, p):
    return "/".join(flat.disp[p])


def print_grouped(title, paths, flat, st, line_fn):
    print()
    print(st.bold(f"{title}: {len(paths)}"))
    if not paths:
        print(st.dim("  none"))
        return
    last_parent = None
    for p in paths:
        parent = flat.disp[p][:-1]
        if parent != last_parent:
            print(st.dim("  " + ("/".join(parent) if parent else "(root)")))
            last_parent = parent
        print("    " + line_fn(p))


def print_lint(label, issues, level, st):
    counts = Counter(i.sev for i in issues)
    summary = f"{counts[ERROR]} errors, {counts[WARN]} warnings, {counts[INFO]} info"
    print(st.bold(f"Lint {tag(label)}  -  {summary}"))
    shown = [i for i in sorted(issues, key=lambda x: (x.line, x.sev)) if i.sev <= level]
    for i in shown:
        name = SEV_NAME[i.sev]
        name = st.red(name) if i.sev == ERROR else st.yellow(name) if i.sev == WARN else st.dim(name)
        where = f"{i.where}: " if i.where else ""
        print(f"  {name} line {i.line:<5} {where}{i.msg}")
    if not shown:
        print(st.dim("  nothing to report at this level"))
    print()


def print_diff(a, b, prefix, only, show_equiv, st):
    added, removed, changed, equiv, blk_add, blk_rem = compare(a, b, prefix)
    A, B = tag("A"), tag("B")

    print(f"{A}: {len(a.leaves)} keys")
    print(f"{B}: {len(b.leaves)} keys")
    if prefix:
        print(f"Section: {'/'.join(prefix)}")
    print(f"Summary: {len(added)} only in {B}, {len(removed)} only in {A}, "
          f"{len(changed)} changed, {len(equiv)} equivalent spelling")

    want = lambda name: not only or name in only

    if want("added"):
        print_grouped(f"Only in {B} - added", added, b, st,
                      lambda p: st.green("+ ") + f"{b.disp[p][-1]} = {fmt_values(b.leaves[p])}")
    if want("removed"):
        print_grouped(f"Only in {A} - removed", removed, a, st,
                      lambda p: st.red("- ") + f"{a.disp[p][-1]} = {fmt_values(a.leaves[p])}")
    if want("changed"):
        print_grouped(f"Changed, {A} -> {B}", changed, b, st,
                      lambda p: st.yellow("~ ") + f"{b.disp[p][-1]}:  A {fmt_values(a.leaves[p])}"
                                                  f"  ->  B {fmt_values(b.leaves[p])}")
    if want("added") and blk_add:
        print()
        print(st.bold(f"New sections only in {B}: {len(blk_add)}"))
        for p in blk_add:
            print("  " + st.green("+ ") + show_path(b, p))
    if want("removed") and blk_rem:
        print()
        print(st.bold(f"Sections only in {A}: {len(blk_rem)}"))
        for p in blk_rem:
            print("  " + st.red("- ") + show_path(a, p))
    if show_equiv:
        print_grouped(f"Same value, different spelling, {A} == {B}", equiv, b, st,
                      lambda p: f"{b.disp[p][-1]}:  A {fmt_values(a.leaves[p])}"
                                f"  ==  B {fmt_values(b.leaves[p])}")

    return bool(added or removed or changed or blk_add or blk_rem)


# ----------------------------------------------------------------------
#  Main
# ----------------------------------------------------------------------
def load(path, dump, all_dups):
    """Return (flat or None, issues, parse_error_message or None)."""
    try:
        with open(path, encoding="utf-8-sig", errors="replace") as f:
            text = f.read()
    except OSError as e:
        print(f"error: cannot read {path}: {e}", file=sys.stderr)
        sys.exit(2)

    issues = []
    scan_text(text, issues)
    try:
        tokens = tokenize(text, issues)
        check_braces(tokens, issues)
        tokens = prepare_tokens(tokens, issues)
        entries = parse(tokens)
    except ParseError as e:
        # do not repeat a problem the scans above already reported on the same line
        if not any(i.sev == ERROR and i.line == e.line for i in issues):
            issues.append(Issue(ERROR, e.line, "", e.msg))
        return None, issues, str(e)

    lint_tree(entries, issues, dump, all_dups)
    return flatten(entries), issues, None


def main():
    ap = argparse.ArgumentParser(description="Lint and compare Valve KeyValues files.")
    ap.add_argument("file_a")
    ap.add_argument("file_b", nargs="?", help="second file; omit to only lint file_a")
    ap.add_argument("--section", default="",
                    help="only compare keys under this path, e.g. GameInfo/ConVars")
    ap.add_argument("--only", action="append", choices=["added", "removed", "changed"],
                    help="show only these diff categories (repeatable)")
    ap.add_argument("--equivalent", action="store_true",
                    help="also list keys whose spelling differs but value is the same (true vs 1)")
    ap.add_argument("--cvars", metavar="FILE",
                    help="cvar dump used to check names, flags, types and ranges")
    ap.add_argument("--no-lint", action="store_true", help="skip the lint checks")
    ap.add_argument("--lint-level", choices=["error", "warn", "info"], default="warn",
                    help="lowest severity to print (default: warn)")
    ap.add_argument("--all-duplicates", action="store_true",
                    help="report repeated keys in every block, not just ConVars "
                         "(elsewhere repeats are usually legit lists such as SearchPaths)")
    ap.add_argument("--no-color", action="store_true")
    args = ap.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    if os.name == "nt":
        os.system("")  # enables ANSI colors in the Windows console

    # Labels always carry the file name: "A (gameinfo.gi)". If both files share a
    # name, the full path is used so they can still be told apart.
    name_a, name_b = os.path.basename(args.file_a), os.path.basename(args.file_b or "")
    if args.file_b and name_a == name_b:
        name_a, name_b = args.file_a, args.file_b
    NAMES["A"], NAMES["B"] = name_a, name_b

    st = Style(sys.stdout.isatty() and not args.no_color)
    level = {"error": ERROR, "warn": WARN, "info": INFO}[args.lint_level]
    prefix = tuple(part.lower() for part in args.section.split("/") if part)
    dump = load_dump(args.cvars) if args.cvars else None

    files = [("A", args.file_a)] + ([("B", args.file_b)] if args.file_b else [])
    loaded = {}
    exit_code = 0
    try:
        for label, path in files:
            flat, issues, perr = load(path, dump, args.all_duplicates)
            loaded[label] = flat
            shown = issues if not args.no_lint else [i for i in issues if i.sev == ERROR]
            if not args.no_lint or perr:
                print_lint(label, shown, level, st)
            if perr:
                print(st.red(f"Cannot parse {tag(label)}: {perr}"))
                print()
                exit_code = 2
            elif not args.no_lint and any(i.sev == ERROR for i in issues):
                exit_code = 2

        if args.file_b and loaded["A"] is not None and loaded["B"] is not None:
            differs = print_diff(loaded["A"], loaded["B"], prefix,
                                 set(args.only or []), args.equivalent, st)
            if differs and exit_code == 0:
                exit_code = 1
        elif args.file_b:
            bad = " and ".join(tag(l) for l in ("A", "B") if loaded.get(l) is None)
            print(f"Diff skipped: {bad} could not be parsed.")
        sys.stdout.flush()
    except BrokenPipeError:   # e.g. piped into `head`
        sys.exit(exit_code or 1)

    sys.exit(exit_code)


if __name__ == "__main__":
    main()
