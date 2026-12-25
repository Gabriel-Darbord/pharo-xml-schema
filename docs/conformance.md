# Conformance

## The test suite of the W3C

The [test suite of the W3C](https://github.com/w3c/xsdtests) has schemas and documents from several contributors, each one with the expected answer. The tests read it at the commit `7bc3365c652a322f3d762021b3879eb92dae7e30`. This repository does not hold a copy, because the suite comes under the document licence of the W3C.

The suite is for the versions 1.0 and 1.1 of the standard. These tests do not count here:

- tests that the suite marks as being only for version 1.1,
- tests that the suite marks as disputed, either the test or the standard,
- tests for which the suite gives no fixed answer.

[conformance-apart.txt](conformance-apart.txt) lists them, with the reason.

All other tests count. [conformance-results.md](conformance-results.md) has the figures for each contributor. It also lists every test with another answer than the expected one, with the sentence of the standard that explains it. The contributors IBM and Saxonica have a low share, because few of their tests count for version 1.0, and some of these use elements that only version 1.1 has.

A test for a document counts as failed when its schema is refused, also when the expected answer is "invalid".

### Run it

```sh
git clone https://github.com/w3c/xsdtests
git -C xsdtests checkout 7bc3365c652a322f3d762021b3879eb92dae7e30
XSDTESTS=$PWD/xsdtests path/to/pharo Pharo.image test XML-Schema-Suite
```

The image needs the groups `Suite` and `default` of the baseline. These variables say what to run:

| Variable | Meaning |
| --- | --- |
| `XSDTESTS` | the directory of the suite. Without it these tests are skipped |
| `XSDTESTS_EVERY` | with 10, only one test of ten runs, and also every test that has an explanation |
| `XSDTESTS_REPORT` | a directory. The two pages with the results are written there |

The tests fail when an answer has no explanation, when an explanation is no longer needed, or when less than 99 % of the answers are as expected. CI runs the whole suite on every version of Pharo, and it fails when the pages in this directory are not up to date.

### Does it find faults?

These faults were put into the code, one at a time, to see that a test fails:

| Fault | What finds it |
| --- | --- |
| a month always counts as 30 days in the order of durations | `XSBuiltInTypesTest`, `XSFacetTest` |
| a `keyref` also sees keys from other parts of the document | `XSIdentityTest`, and two tests of the suite |
| a restriction of a content model is not checked | `XSRestrictionTest`, and many tests of the suite |

The suite has no test for the first one.

## Rules that are not checked

- **`cos-ct-extends.1.5`**: an extension has to be possible in two steps, from a type near the root of the hierarchy. A type that breaks this rule is accepted.
- **`enumeration-required-notation`** for the members of a union: `NOTATION` itself can be a member, as a test of the suite expects it. Elements, attributes and lists cannot use it.
- **`cos-nonambig`** for very large content models: the search for an ambiguity stops after a number of states that real schemas do not reach. The model is then accepted.
- **`schema-loc`**: a file that is not found is no error, as the standard allows. Only a missing component is an error.
- **`anyURI`**: the general syntax of an address is checked, but not the rules of `http` or of another scheme. The standard asks for this.

The standard also names information that a processor can add to a document (the *post-schema-validation infoset*). A program gets the types, the values, the default values and the errors. It does not get the properties `[validation attempted]`, `[validity]`, `[schema information]`, `[notation]` and the tables of keys and IDs as such.

## Where the standard leaves a choice

- **Names** follow XML 1.0 in its second edition, which the standard names. A later edition allows more characters.
- **Unicode categories and blocks** in regular expressions are those of Unicode 4.0.0. Blocks have their names in the standard, or their names in Unicode 4.0.0.
- **The root element** needs a declaration or `xsi:type`. When it has none, this is the error `cvc-elt.1`, and the elements in it are checked as far as declarations exist.
- **A year 0** does not exist, as in the second edition.
- **An `IDREF`** can refer to an ID in a list or in a union.
- **An abstract element** is not a member of its own substitution group.
- **A tree and a text** give the same errors. Their order can differ: for a text they are sorted by their place, and for a tree the errors of keys come last.
