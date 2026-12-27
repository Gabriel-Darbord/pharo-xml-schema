"""Compare the validation of version 1.1 with the Python library xmlschema.

    python version11.py make DIRECTORY [--seed 1] [--count 500]
    python version11.py compare DIRECTORY

"make" copies the schemas of version-1.1/ to DIRECTORY and writes documents.txt for each one: pairs of
a valid document and the same document with one change. The same seed gives the same documents.
Then Pharo writes its answers: (XSComparison11 in: 'DIRECTORY' asFileReference) run
"compare" asks xmlschema, and prints each document where the answers, the types or the values differ.
It fails when there is one, unless KNOWN has its reason.
"""
import argparse
import copy
import random
import re
import shutil
import sys
import xml.etree.ElementTree as ET
from datetime import date, timedelta
from decimal import Decimal
from pathlib import Path

import xmlschema

SCHEMAS = Path(__file__).resolve().parent / 'version-1.1'
XSI = '{http://www.w3.org/2001/XMLSchema-instance}'
ORDER = '{urn:order}'
PARTNER = '{urn:partner}'
WORDS = ['book', 'pen', 'lamp', 'desk', 'x1', 'long-name']


def element(name, content=(), **attributes):
    result = ET.Element(name, {key: str(value) for key, value in attributes.items() if value is not None})
    if isinstance(content, (list, tuple)):
        result.extend(content)
    else:
        result.text = str(content)
    return result


def some(rng, low, high, make):
    return [make(number) for number in range(rng.randint(low, high))]


def maybe(rng, value):
    return value if rng.random() < 0.5 else None


# One function for each schema. It makes a valid document.

def shipments(rng):
    def shipment(number):
        start = date(2026, 1, 1) + timedelta(rng.randrange(400))
        express = rng.choice([None, 'true', 'false', '1'])
        end = start + timedelta(rng.randint(1, 3 if express in ('true', '1') else 40))
        lines, total = [], Decimal(0)
        for _ in range(rng.randint(1, 3)):
            price, count = Decimal(rng.randint(0, 2000)) / 100, rng.choice([None, 1, 2, 12])
            total += price * (count or 1)
            lines.append(element('line', rng.choice(WORDS), price=price, count=count))
        return element('shipment', [element('start', start), element('end', end), *lines, element('total', total)],
                       number=number + 1, express=express)
    return element('shipments', some(rng, 1, 3, shipment))


def inherited(rng):
    def one(_):
        kind = rng.choice([None, 'range', 'steppedRange', 'smallRange'])
        step = rng.randint(1, 9 if kind == 'smallRange' else 50)
        low = rng.randint(-50, 50)
        content = [element('low', low), element('high', low + step * rng.randint(0, 5))]
        if kind in ('steppedRange', 'smallRange'):
            content.append(element('step', step))
        result = element('range', content)
        if kind:
            result.set(XSI + 'type', kind)
        return result
    return element('ranges', some(rng, 1, 3, one))


def payments(rng):
    def payment(_):
        amount = rng.choice(['5', '999.99', '1000', '1000.01', '2500', '9000'])
        kind = rng.choice(['card', 'transfer', 'iban', 'cash', 'gift'])
        if kind == 'card':
            content = [element('number', rng.choice(['1234', '4970101122334455'])),
                       element('until', rng.choice(['', '2029-07', '2030-12Z']))]
            if Decimal(amount) > 1000:
                content.append(element('check', rng.choice(['true', '0'])))
            return element('payment', content, kind='card', amount=amount, iban=maybe(rng, 'FR76'))
        if kind in ('transfer', 'iban'):
            return element('payment', [element('day', '2026-03-01')] if rng.random() < 0.5 else [],
                           kind=rng.choice(['transfer', ' transfer ']) if kind == 'transfer' else maybe(rng, 'cash'),
                           amount=amount, iban=rng.choice(['FR76', 'DE12']))
        if kind == 'cash':
            amount = '3000'
        return element('payment', [element('note', word) for word in rng.sample(WORDS, rng.randint(1, 2))],
                       kind=rng.choice(['cash', 'gift', None]) if kind == 'gift' and amount != '9000' else kind, amount=amount)
    return element('payments', some(rng, 1, 4, payment))


def inheritable(rng):
    values = {'text': WORDS[:4], 'metre': ['1.5', '2.0', '03'], 'inch': ['7', '-012']}
    outer = rng.choice(list(values))

    def part(_):
        own = rng.choice([None, *values])

        def size(_):
            unit = own or outer
            return element('size', rng.choice(values[unit]), round=rng.choice([None, 'false']) if unit == 'metre' else None)
        return element('part', some(rng, 1, 3, size), unit=own)
    return element('report', some(rng, 1, 3, part), unit=outer, day=maybe(rng, '2026-05-01'))


def extra(rng):
    name = rng.choice(['colour', 'note', 'box'])
    return element(PARTNER + name, [element(PARTNER + 'inner', 'a')] if name == 'box' else rng.choice(WORDS))


def partner(rng):
    def order(_):
        return element(ORDER + 'order', [
            element(ORDER + 'customer', rng.choice(['Ann', ' Ann  Lee '])),
            *some(rng, 1, 3, lambda _: element(ORDER + 'item', rng.choice(WORDS))),
            element(ORDER + 'paid', rng.choice(['true', '0'])),
            *some(rng, 0, 2, lambda _: extra(rng))])
    return element(ORDER + 'orders', some(rng, 1, 3, order))


def interleave(rng):
    def order(_):
        content = [element(ORDER + 'customer', 'Ann')]
        content += some(rng, 1, 2, lambda _: element(ORDER + rng.choice(['item', 'colour']), rng.choice(WORDS)))
        if rng.random() < 0.5:
            content.append(element(ORDER + 'closed', some(rng, 0, 1, lambda _: extra(rng)), day=maybe(rng, '2026-05-01')))
        for _ in range(rng.randint(0, 3)):
            content.insert(rng.randint(0, len(content)), rng.choice([extra(rng), element('local', '5')]))
        return element(ORDER + 'order', content)
    return element(ORDER + 'orders', some(rng, 1, 3, order))


def override(rng):
    def person(_):
        return element('person', [element('name', rng.choice(['Ann', ' Bo  Li '])), element('age', rng.choice([18, 40, 255, '030'])),
                                  *some(rng, 0, 2, lambda _: element('mail', 'a@b.org'))], since=rng.choice([None, '1999', '2001Z']))
    return element('people', some(rng, 1, 3, person))


def defaults(rng):
    def item(_):
        visible = rng.choice([None, 'true', '0'])
        rank = rng.choice(['1', '1.99', '-3.0'] if visible == '0' else ['2', '10.50', '0.0'])
        content = [element('tags', rng.choice(['', 'a', ' a  b '])), element('wait', rng.choice(['', 'P1DT2H', 'PT90S'])),
                   element('size', rng.choice(['', '12', 'big']))]
        content += some(rng, 0, 1, lambda _: element('state', rng.choice(['', 'ready', ' ready '])))
        return element('item', content, visible=visible, rank=maybe(rng, rank), on=maybe(rng, '2026-05-01Z'),
                       stamp=rng.choice([None, '2026-05-01T10:00:00+02:00']))
    return element('items', some(rng, 1, 3, item))


def groups(rng):
    def card(_):
        content = [element('name', 'Ann'), *some(rng, 0, 3, lambda n: element('phone', n)),
                   *some(rng, 1, 2, lambda n: element('mail', 'a@b.org')), *some(rng, 0, 1, lambda _: extra(rng))]
        work = rng.random() < 0.5
        if work:
            content += [element('company', 'Pen'), *some(rng, 0, 1, lambda _: element('room', 12))]
        rng.shuffle(content)
        result = element('card', content)
        if work:
            result.set(XSI + 'type', 'workCard')
        return result
    return element('cards', some(rng, 1, 3, card))


VALUES = {
    'even': ['0', '-2', '+004', '1000000000000000000000'],
    'stamp': ['2026-01-01T00:00:00Z', '2026-01-01T24:00:00+14:00', '2024-02-29T10:00:00.50-05:00'],
    'local': ['10:00:00', '24:00:00', '23:59:59.9'],
    'zoned': ['2026-01-01Z', '2000-01-01-01:00', '2000-01-01Z'],
    'years': ['P1Y', 'P14M', '-P0Y', 'P1Y2M'],
    'sorted': ['1', '1 2 2 9', '-5 0'],
    'either': ['4', '3', 'true', 'word', '1', '0'],
    'year': ['2026', '-0004', '0000', '12026', '2026Z'],
}
VALUES['either'].remove('3')


def values(rng):
    def value(_):
        name = rng.choice(list(VALUES))
        return element(name, rng.choice(VALUES[name]))
    return element('values', some(rng, 1, 6, value))


def substitution(rng):
    def block(_):
        name = rng.choice(['heading', 'number'])
        return element(name, rng.choice(['A1', 'B22']))
    return element('page', [element(rng.choice(['title', 'heading']), 'a  b'), *some(rng, 0, 3, block),
                            element('index', some(rng, 1, 2, lambda _: element(rng.choice(['title', 'heading']), 'c')))])


def keys(rng):
    size = rng.randint(1, 4)

    def member(number):
        others = [other for other in range(size) if other != number]
        friends = rng.sample(others, min(len(others), rng.randint(0, 2)))
        return element('member', [element('friend', rng.choice(['m', 'n']) + str(other)) for other in friends],
                       number=number, id=f'm{number}', nick=f'n{number}')
    return element('team', [*[member(number) for number in range(size)], element('lead', rng.randrange(size))])


SETS = [shipments, inherited, payments, inheritable, partner, interleave, override, defaults, groups, values, substitution, keys]

# One change of a document. A function answers None when it finds no place for its change.

TEXTS = ['', ' ', '0', '1', '-1', '3', '07', '1.5', '12.50', '99999999999999999999', 'true', 'x', 'a b', '2026-02-30', '2026-12-25',
         '1999-12-31', '2026-12-25Z', '2026-12-25T10:00:00', '2026-12-25T10:00:00Z', '24:00:00', '10:00:00Z', 'P1Y', 'P1D', '2030-01',
         '9 1', '1 9', 'card', 'transfer', 'cash', 'text', 'metre', 'inch', 'm0', 'n1', 'A1', 'ready', 'FR76']


def parents(root):
    return [(parent, index) for parent in root.iter() for index in range(len(parent))]


def remove(rng, root):
    if places := parents(root):
        parent, index = rng.choice(places)
        del parent[index]
        return True


def repeat(rng, root):
    if places := parents(root):
        parent, index = rng.choice(places)
        parent.insert(index, copy.deepcopy(parent[index]))
        return True


def move(rng, root):
    if places := [place for place in parents(root) if len(place[0]) > 1]:
        parent, index = rng.choice(places)
        child = parent[index]
        parent.remove(child)
        parent.insert(rng.choice([other for other in range(len(parent) + 1) if other != index]), child)
        return True


def rename(rng, root):
    child = rng.choice(list(root.iter()))
    names = sorted({each.tag for each in root.iter()} - {child.tag})
    if names:
        child.tag = rng.choice(names)
        return True


def insert(rng, root):
    parent = rng.choice(list(root.iter()))
    name = rng.choice([PARTNER + 'note', PARTNER + 'colour', PARTNER + 'bad', 'local', ORDER + 'other', ORDER + 'colour'])
    parent.insert(rng.randint(0, len(parent)), element(name, rng.choice(WORDS)))
    return True


def change_text(rng, root):
    if leaves := [each for each in root.iter() if len(each) == 0]:
        leaf = rng.choice(leaves)
        text = rng.choice(TEXTS)
        # A number near the old one breaks an assertion more often than any other text.
        if re.fullmatch(r'-?\d{1,9}', leaf.text or '') and rng.random() < 0.7:
            text = str(int(leaf.text) + rng.randint(-60, 60))
        if text != (leaf.text or ''):
            leaf.text = text
            return True


def attribute(rng, root):
    places = [(each, name) for each in root.iter() for name in each.attrib]
    return rng.choice(places) if places else (None, None)


def change_attribute(rng, root):
    owner, name = attribute(rng, root)
    if owner is not None:
        text = rng.choice(['range', 'steppedRange', 'smallRange', 'card', 'workCard', 'xs:int'] if name == XSI + 'type' else TEXTS)
        if owner.get(name) != text:
            owner.set(name, text)
            return True


def remove_attribute(rng, root):
    owner, name = attribute(rng, root)
    if owner is not None:
        del owner.attrib[name]
        return True


def add_attribute(rng, root):
    owner, name = attribute(rng, root)
    target = rng.choice(list(root.iter()))
    if owner is not None and name not in target.attrib:
        target.set(name, owner.get(name))
        return True


CHANGES = [remove, repeat, move, move, rename, insert, insert, change_text, change_text, change_text, change_attribute,
           change_attribute, remove_attribute, add_attribute]


def written(root):
    return ET.tostring(root, encoding='unicode')


def make(directory, seed, count):
    for made in SETS:
        name = made.__name__
        target = directory / name
        shutil.copytree(SCHEMAS / name, target, dirs_exist_ok=True)
        with open(target / 'documents.txt', 'w', encoding='utf-8', newline='\n') as output:
            for number in range(1, count + 1):
                rng = random.Random(f'{seed} {name} {number}')
                root = made(rng)
                if not len(root):
                    root = made(random.Random(f'{seed} {name} {number} again'))
                before = written(root)
                after, change = before, None
                while after == before:
                    changed, change = copy.deepcopy(root), rng.choice(CHANGES)
                    if change(rng, changed):
                        after = written(changed)
                print(f'{number}-valid', '', before, sep='\t', file=output)
                print(f'{number}-changed', change.__name__, after, sep='\t', file=output)
    print(f'{len(SETS)} schemas, {len(SETS) * count} pairs')


# What xmlschema answers, in the form that Pharo writes.

def plain(text):
    return re.sub(r'[^\w.:+-]', lambda found: '%%%02X' % ord(found[0]), text, flags=re.ASCII)


def shown(value):
    if value is None:
        return ''
    if isinstance(value, bool):
        return 'true' if value else 'false'
    if isinstance(value, Decimal):
        return format(value.normalize(), 'f') if value else '0'
    if isinstance(value, (list, tuple)):
        return '%20'.join(map(shown, value))
    return plain(str(value))


def type_name(xsd_type):
    if xsd_type is None:
        return 'anyType'
    return xsd_type.local_name or 'in ' + type_name(xsd_type.base_type)


def answers(schema, document):
    """Answer the first error or None, and a description of each element in the order in which they end."""
    found = []

    def element_ends(data, xsd_element, xsd_type):
        # The type anyType declares no attributes, so their values have no type.
        attributes = [] if xsd_type.local_name == 'anyType' else data.attributes or []
        shown_attributes = ' '.join(sorted(f'{name}={value}' for name, value in attributes if name[0] != '{'))
        text = data.text if xsd_type.has_simple_content() else ''
        found.append(f"{data.tag.rpartition('}')[2]}:{type_name(xsd_type)}[{shown_attributes}]{text or ''}")
        return data

    # The mode "strict" stops at the first error. The mode "lax" loses errors below an inheritable attribute.
    try:
        schema.decode(document, validation='strict', element_hook=element_ends, value_hook=lambda value, _: shown(value))
    except xmlschema.XMLSchemaValidationError as error:
        return error.reason, found
    except KeyError as error:  # An xsi:type that the schema does not have.
        return str(error), found
    except OverflowError as error:
        return f'overflow: {error}', found
    # Only this one looks for the ID of each IDREF.
    return next((error.reason for error in schema.iter_errors(document)), None), found


# The answers of xmlschema that the standard does not allow. docs/comparison.md explains them.
KNOWN = {
    'a decimal number with a space': lambda answer, reason, error: error is None and re.search(r"'\d+ \d+' is no decimal", reason),
    'a year with many digits': lambda answer, reason, error: answer == 'valid' and str(error).startswith('overflow: year'),
}


def compare(directory):
    total = different = typed = 0
    known = dict.fromkeys(KNOWN, 0)
    for made in SETS:
        target = directory / made.__name__
        schema = xmlschema.XMLSchema11(str(target / 'schema.xsd'))
        valid = {'valid': 0, 'changed': 0}
        wrong = 0
        with open(target / 'documents.txt', encoding='utf-8') as documents, open(target / 'pharo.txt', encoding='utf-8') as pharo:
            for document, line in zip(documents, pharo, strict=True):
                name, change, text = document.rstrip('\n').split('\t')
                other_name, answer, reason, elements = line.rstrip('\n').split('\t')
                assert name == other_name
                error, found = answers(schema, text)
                elements = elements.split('|')
                expected = 'invalid' if error else 'valid'
                total += 1
                if expected == 'valid':
                    valid[name.partition('-')[2]] += 1
                # After an error the two programs go on in different ways, so only valid documents have the same elements for sure.
                same_types = elements == found
                typed += expected == answer == 'valid' and same_types
                if expected == answer and (same_types or expected == 'invalid'):
                    continue
                if case := next((case for case, holds in KNOWN.items() if holds(answer, reason, error)), None):
                    known[case] += 1
                    continue
                wrong += 1
                print(f'{target.name} {name} ({change})\n  {text}\n  Pharo     {answer} {reason}\n  xmlschema {expected} '
                      + (error or '').replace('\n', ' '))
                if expected == answer:
                    print('  Pharo     ', *(each for each in elements if each not in found))
                    print('  xmlschema ', *(each for each in found if each not in elements))
        different += wrong
        print(f"{target.name}: {valid['valid']} valid documents and {valid['changed']} valid ones after a change, "
              f'{wrong} with another answer', file=sys.stderr)
    print(f'{total} documents. {typed} are valid with the same types and values. {different} have another answer.', file=sys.stderr)
    for case, count in known.items():
        print(f'{count} more have a known fault of xmlschema: {case}', file=sys.stderr)
    return different


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument('command', choices=['make', 'compare'])
    parser.add_argument('directory', type=Path)
    parser.add_argument('--seed', type=int, default=1)
    parser.add_argument('--count', type=int, default=500, help='pairs for each schema')
    options = parser.parse_args()
    if options.command == 'make':
        make(options.directory, options.seed, options.count)
    else:
        sys.exit(compare(options.directory) > 0)
