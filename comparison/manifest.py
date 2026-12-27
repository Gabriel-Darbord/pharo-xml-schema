#!/usr/bin/env python3 -I
"""Read the manifests of the W3C suite, without the code of this library.

Usage: manifest.py SUITE 1.0|1.1
Prints one line for each test that counts: its key and the expected answer.
"""
import collections
import posixpath
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

TS = "{http://www.w3.org/XML/2004/xml-schema-test-suite/}"
HREF = "{http://www.w3.org/1999/xlink}href"
TOKENS = {
    "1.0": {"1.0", "Unicode_4.0.0"},
    "1.1": {"1.1", "Unicode_6.0.0", "restricted-xpath-in-CTA"},
}


def holds(node, tokens):
    version = node.get("version")
    return version is None or bool(set(version.split()) & tokens)


def expectation(test, tokens):
    answers = [e for e in test.findall(TS + "expected") if holds(e, tokens)]
    named = [e for e in answers if e.get("version")]
    chosen = (named or answers)[:1]
    return chosen[0].get("validity") if chosen else None


def cases(suite, tokens):
    root = ET.parse(suite / "suite.xml").getroot()
    for ref in root.iter(TS + "testSetRef"):
        manifest = ET.parse(suite / posixpath.normpath(ref.get(HREF))).getroot()
        if not holds(manifest, tokens):
            continue
        for group in manifest.findall(TS + "testGroup"):
            if not holds(group, tokens):
                continue
            for test in group:
                if test.tag not in (TS + "schemaTest", TS + "instanceTest") or not holds(test, tokens):
                    continue
                current = test.find(TS + "current")
                if current is not None and current.get("status", "").startswith("disputed"):
                    continue
                answer = expectation(test, tokens)
                if answer in ("valid", "invalid"):
                    kind = test.tag[len(TS):-4]
                    yield "/".join((manifest.get("name"), group.get("name"), test.get("name"), kind)), answer


if __name__ == "__main__":
    lines = [f"{key} {answer}" for key, answer in cases(Path(sys.argv[1]), TOKENS[sys.argv[2]])]
    print("\n".join(lines))
    kinds = collections.Counter(line.rsplit(" ", 1)[0].rsplit("/", 1)[1] for line in lines)
    print(f"{kinds['schema']} schema tests, {kinds['instance']} instance tests, "
          f"{len(set(lines))} different lines", file=sys.stderr)
