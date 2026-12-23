#!/usr/bin/env python3
"""Export note() entries from a Typst reading project to an Excel workbook.

Expected project layout:
    project/\n      main.typ\n      Template.typ\n      Contents/gp01.typ ...

Run:
    python typst_notes_export.py
    python typst_notes_export.py /path/to/main.typ -o notes.xlsx

Requires: openpyxl (python -m pip install openpyxl)

This parser intentionally supports the data-constructor syntax used by the
project: story-group(...), story-paragraph(...), story-sentence(...), note(...),
string literals, named arguments, comments, and nested parentheses. It does not
execute arbitrary Typst code or evaluate variables/functions inside note data.
"""
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

try:
    from openpyxl import Workbook, load_workbook
    from openpyxl.styles import Alignment, Font, PatternFill
    from openpyxl.utils import get_column_letter
    from openpyxl.worksheet.table import Table, TableStyleInfo
except ImportError:
    print("Missing dependency: openpyxl\nInstall it with: python -m pip install openpyxl", file=sys.stderr)
    raise SystemExit(1)


@dataclass
class Token:
    kind: str
    value: str
    pos: int


class TypstSyntaxError(ValueError):
    pass


def tokenize(source: str) -> list[Token]:
    """Small lexer for the Typst data subset; comments and strings are safe."""
    out: list[Token] = []
    i, n = 0, len(source)
    while i < n:
        c = source[i]
        if c.isspace():
            i += 1
            continue
        if source.startswith("//", i):
            j = source.find("\n", i)
            i = n if j < 0 else j + 1
            continue
        if source.startswith("/*", i):
            depth, j = 1, i + 2
            while j < n and depth:
                if source.startswith("/*", j):
                    depth += 1; j += 2
                elif source.startswith("*/", j):
                    depth -= 1; j += 2
                else:
                    j += 1
            if depth:
                raise TypstSyntaxError(f"Unclosed block comment at character {i}")
            i = j
            continue
        if c == '"':
            start = i
            i += 1
            chars = []
            while i < n:
                if source[i] == '"':
                    i += 1
                    break
                if source[i] == "\\":
                    i += 1
                    if i >= n:
                        raise TypstSyntaxError(f"Bad string escape at character {start}")
                    esc = source[i]
                    mapping = {'n': '\n', 'r': '\r', 't': '\t', '"': '"', '\\': '\\'}
                    chars.append(mapping.get(esc, esc))
                    i += 1
                else:
                    chars.append(source[i]); i += 1
            else:
                raise TypstSyntaxError(f"Unclosed string at character {start}")
            out.append(Token("STRING", "".join(chars), start))
            continue
        if c.isalpha() or c == "_":
            start = i
            i += 1
            while i < n and (source[i].isalnum() or source[i] in "_-?"):
                i += 1
            out.append(Token("IDENT", source[start:i], start))
            continue
        if c in "(){}[],:=":
            out.append(Token(c, c, i)); i += 1
            continue
        # Keep other punctuation as tokens so unsupported expressions fail clearly.
        out.append(Token("OTHER", c, i)); i += 1
    return out


class Parser:
    def __init__(self, tokens: list[Token]):
        self.t = tokens
        self.i = 0

    def peek(self, offset: int = 0) -> Token | None:
        k = self.i + offset
        return self.t[k] if k < len(self.t) else None

    def take(self, kind: str | None = None) -> Token:
        tok = self.peek()
        if tok is None:
            raise TypstSyntaxError("Unexpected end of file")
        if kind is not None and tok.kind != kind:
            raise TypstSyntaxError(f"Expected {kind!r} at character {tok.pos}, got {tok.value!r}")
        self.i += 1
        return tok

    def parse_value(self) -> Any:
        tok = self.peek()
        if tok is None:
            raise TypstSyntaxError("Missing value")
        if tok.kind == "STRING":
            return self.take().value
        if tok.kind == "IDENT":
            name = self.take().value
            if self.peek() and self.peek().kind == "(":
                return self.parse_call(name)
            if name == "none":
                return None
            return {"__identifier__": name}
        if tok.kind == "(":
            self.take("(")
            values = []
            while self.peek() and self.peek().kind != ")":
                values.append(self.parse_value())
                if self.peek() and self.peek().kind == ",": self.take(",")
                elif self.peek() and self.peek().kind != ")":
                    raise TypstSyntaxError(f"Expected comma at character {self.peek().pos}")
            self.take(")")
            return values
        raise TypstSyntaxError(f"Unsupported value {tok.value!r} at character {tok.pos}; note data must use literals")

    def parse_call(self, name: str) -> dict[str, Any]:
        self.take("(")
        positional, named = [], {}
        while self.peek() and self.peek().kind != ")":
            if (self.peek().kind == "IDENT" and self.peek(1)
                    and self.peek(1).kind == ":"):
                key = self.take("IDENT").value
                self.take(":")
                named[key] = self.parse_value()
            else:
                positional.append(self.parse_value())
            if self.peek() and self.peek().kind == ",":
                self.take(",")
            elif self.peek() and self.peek().kind != ")":
                raise TypstSyntaxError(f"Expected comma in {name}() at character {self.peek().pos}")
        self.take(")")
        return {"__call__": name, "args": positional, "kwargs": named}


def find_gp_definition(tokens: list[Token], gp_name: str) -> dict[str, Any]:
    p = Parser(tokens)
    while p.peek():
        if (p.peek().kind == "IDENT" and p.peek().value == "let"
                and p.peek(1) and p.peek(1).kind == "IDENT"
                and p.peek(1).value == gp_name):
            p.take("IDENT"); p.take("IDENT")
            # Skip optional whitespace (not tokenized), then assignment and wrapper.
            if p.peek() and p.peek().kind == "=": p.take("=")
            while p.peek() and not (p.peek().kind == "IDENT" and p.peek().value == "story-group"
                                    and p.peek(1) and p.peek(1).kind == "("):
                p.i += 1
            if not p.peek():
                raise TypstSyntaxError(f"Could not find story-group(...) in definition of {gp_name}")
            p.take("IDENT")
            value = p.parse_call("story-group")
            return value
        p.i += 1
    raise TypstSyntaxError(f"Could not find #let {gp_name} in its file")


def call_name(value: Any, expected: str) -> dict[str, Any]:
    if not isinstance(value, dict) or value.get("__call__") != expected:
        raise TypstSyntaxError(f"Expected {expected}(...), got {value!r}")
    return value


def parse_project(main_path: Path) -> list[dict[str, Any]]:
    main_text = main_path.read_text(encoding="utf-8-sig")
    main_tokens = tokenize(main_text)
    # Follow the article tuple order, not filesystem sorting or import order.
    names: list[str] = []
    for i, tok in enumerate(main_tokens):
        if tok.kind == "IDENT" and tok.value == "let" and i + 1 < len(main_tokens) and main_tokens[i+1].value == "article":
            j = i + 2
            while j < len(main_tokens) and main_tokens[j].kind != "(": j += 1
            j += 1
            while j < len(main_tokens) and main_tokens[j].kind != ")":
                if main_tokens[j].kind == "IDENT" and re.fullmatch(r"gp\d+", main_tokens[j].value):
                    names.append(main_tokens[j].value)
                j += 1
            break
    if not names:
        raise TypstSyntaxError("Could not find gp variables in #let article = (...) in main.typ")

    groups = []
    for name in names:
        gp_file = main_path.parent / "Contents" / f"{name}.typ"
        if not gp_file.exists():
            raise FileNotFoundError(f"Missing source file referenced by main.typ: {gp_file}")
        tree = find_gp_definition(tokenize(gp_file.read_text(encoding="utf-8-sig")), name)
        groups.append((name, call_name(tree, "story-group")))
    return groups


def export(main_path: Path, output_path: Path) -> tuple[int, dict[str, int]]:
    groups = parse_project(main_path)
    rows: list[dict[str, Any]] = []
    paragraph_no = 0
    counters = {"W": 0, "I": 0, "C": 0, "P": 0}

    for source_name, group in groups:
        for paragraph_value in group["args"]:
            paragraph = call_name(paragraph_value, "story-paragraph")
            paragraph_no += 1
            for sentence_index, sentence_value in enumerate(paragraph["args"], start=1):
                sentence = call_name(sentence_value, "story-sentence")
                locator = f"P{paragraph_no:03d}S{sentence_index:02d}"
                for note_value in sentence["args"][1:]:
                    note = call_name(note_value, "note")
                    args, kwargs = note["args"], note["kwargs"]
                    if len(args) < 2:
                        raise TypstSyntaxError(f"note() in {source_name} must have code and term")
                    code, term = args[0], args[1]
                    if not isinstance(code, str) or not isinstance(term, str):
                        raise TypstSyntaxError(f"note() code/term must be string literals in {source_name}")
                    normalized = code.upper()
                    if len(normalized) == 1:
                        level, kind = "N", normalized
                    elif len(normalized) == 2:
                        level, kind = normalized[0], normalized[1]
                    else:
                        raise TypstSyntaxError(f"Invalid note code {code!r} in {source_name}")
                    if level not in ("N", "I", "K") or kind not in counters:
                        raise TypstSyntaxError(f"Invalid note code {code!r} in {source_name}")
                    counters[kind] += 1
                    pdf_no = f"{kind}{counters[kind]}"
                    rows.append({
                        "Excel No.": len(rows) + 1,
                        "PDF No.": pdf_no,
                        "Type": kind,
                        "Importance": level,
                        "Term": term,
                        "POS": kwargs.get("pos"),
                        "IPA": kwargs.get("ipa"),
                        "English": kwargs.get("en"),
                        "Chinese": kwargs.get("zh"),
                        "Locator": locator,
                        "Source": f"Contents/{source_name}.typ",
                    })

    headers = ["Excel No.", "PDF No.", "Type", "Importance", "Term", "POS", "IPA",
               "English", "Chinese", "Locator", "Source"]
    wb = Workbook()
    all_ws = wb.active
    all_ws.title = "All Notes"
    sheet_specs = [("All Notes", rows)] + [
        ("Words (W)", [r for r in rows if r["Type"] == "W"]),
        ("Idioms (I)", [r for r in rows if r["Type"] == "I"]),
        ("Collocations (C)", [r for r in rows if r["Type"] == "C"]),
        ("Phrases (P)", [r for r in rows if r["Type"] == "P"]),
    ]
    for idx, (sheet_name, sheet_rows) in enumerate(sheet_specs):
        ws = all_ws if idx == 0 else wb.create_sheet(sheet_name)
        ws.append(headers)
        for row in sheet_rows:
            ws.append([row[h] for h in headers])
        ws.freeze_panes = "A2"
        ws.auto_filter.ref = ws.dimensions
        ws.row_dimensions[1].height = 24
        for cell in ws[1]:
            cell.font = Font(bold=True, color="FFFFFF")
            cell.fill = PatternFill("solid", fgColor="4472C4")
            cell.alignment = Alignment(horizontal="center", vertical="center")
        widths = [12, 12, 9, 12, 30, 12, 20, 65, 55, 14, 24]
        for col, width in enumerate(widths, start=1):
            ws.column_dimensions[get_column_letter(col)].width = width
        for row_cells in ws.iter_rows(min_row=2):
            for cell in row_cells:
                cell.alignment = Alignment(vertical="top", wrap_text=(cell.column in (8, 9)))
        if sheet_rows:
            ref = f"A1:{get_column_letter(len(headers))}{len(sheet_rows)+1}"
            tab = Table(displayName=f"NotesTable{idx+1}", ref=ref)
            tab.tableStyleInfo = TableStyleInfo(name="TableStyleMedium2", showRowStripes=True,
                                                showColumnStripes=False)
            ws.add_table(tab)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    wb.save(output_path)
    return len(rows), {k: sum(1 for r in rows if r["Type"] == k) for k in ("W", "I", "C", "P")}


def main() -> None:
    ap = argparse.ArgumentParser(description="Export Typst notes to an Excel workbook.")
    ap.add_argument("main", nargs="?", default="main.typ", help="Path to main.typ (default: ./main.typ)")
    ap.add_argument("-o", "--output", default="Typst_Notes_Export.xlsx", help="Output .xlsx path")
    args = ap.parse_args()
    main_path = Path(args.main).expanduser().resolve()
    output_path = Path(args.output).expanduser().resolve()
    if not main_path.is_file():
        ap.error(f"main.typ not found: {main_path}")
    try:
        total, counts = export(main_path, output_path)
    except Exception as exc:
        print(f"Export failed: {exc}", file=sys.stderr)
        raise SystemExit(2)
    print(f"Exported {total} notes -> {output_path}")
    print("By type: " + ", ".join(f"{k}={v}" for k, v in counts.items()))


if __name__ == "__main__":
    main()
