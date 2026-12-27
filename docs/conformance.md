# Conformance

## The test suite of the W3C

The [test suite of the W3C](https://github.com/w3c/xsdtests) has schemas and documents from several contributors, each one with the expected answer. The tests read it at the commit `7bc3365c652a322f3d762021b3879eb92dae7e30`. This repository does not hold a copy, because the suite comes under the document licence of the W3C.

The suite is for the versions 1.0 and 1.1 of the standard, and the tests run it once for each version. The two runs have their own lists of tests, their own expected answers and their own pages:

| | Version 1.0 | Version 1.1 |
| --- | --- | --- |
| Results for each contributor, and each different answer | [conformance-results.md](conformance-results.md) | [conformance-1.1-results.md](conformance-1.1-results.md) |
| Tests that do not count, with the reason | [conformance-apart.txt](conformance-apart.txt) | [conformance-1.1-apart.txt](conformance-1.1-apart.txt) |

These tests do not count:

- tests that the suite marks as being for another version only,
- tests that the suite marks as disputed, either the test or the standard,
- tests for which the suite gives no fixed answer.

All other tests count. Each different answer has the sentence of the standard that explains it. The page of 1.1 also has the figures of the tests that count only for 1.1, and of those with another expected answer than for 1.0. So the many tests that both versions share cannot hide a rule that is missing.

A test for a document counts as failed when its schema is refused, also when the expected answer is "invalid".

This library passes nearly all of these tests, but it does not claim to conform to the standard as a whole. It leaves out [a few rules](#rules-that-are-not-checked), and its [part of XPath](version-1.1.md#the-expressions) is not all of XPath 2.0.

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
| `XSDTESTS_REPORT` | a directory. The four pages with the results are written there |

The tests fail when an answer has no explanation, when an explanation is no longer needed, or when less than 99 % of the answers are as expected. CI runs the whole suite on every version of Pharo, and it fails when the pages in this directory are not up to date.

### Does it find faults?

These faults were put into the code, one at a time, to see that a test fails:

| Fault | What finds it |
| --- | --- |
| a month always counts as 30 days in the order of durations | `XSBuiltInTypesTest`, `XSFacetTest` |
| a `keyref` also sees keys from other parts of the document | `XSIdentityTest`, and two tests of the suite |
| a restriction of a content model is not checked | `XSRestrictionTest`, and many tests of the suite |

| the assertions of the base type are ignored | `XSAssertionTest`, tests of the suite for 1.1, and the [comparison](comparison.md#version-11-with-xmlschema) |
| the last alternative with a true condition wins, not the first one | `XSTypeAlternativeTest`, a test of the suite for 1.1, and the comparison |
| open content with the mode `suffix` is allowed between required elements | `XSOpenContentTest`, tests of the suite for 1.1, and the comparison |

The suite has no test for the first one.

## Two lists of tests

`XSSuiteVersion` says how a list is made:

| | 1.0 | 1.1 |
| --- | --- | --- |
| Tokens of the suite that hold | `1.0`, `Unicode_4.0.0` | `1.1`, `Unicode_6.0.0`, `restricted-xpath-in-CTA` |
| Tests for schemas | 14392 | 15333 |
| Tests for documents | 25071 | 26287 |

A set, a group, a test or an expected answer can name the tokens for which it counts. It counts when one of them holds. A group inherits this from its set, and a test from its group. When a test has several answers that count, an answer that names a token goes before one that names none.

The tests compare the count and the SHA-256 of each list with fixed values. A second program, [manifest.py](../comparison/manifest.py), reads the suite without any code of this library and gives the same lists.

### What version 1.1 needed

The lists were fixed before the work on version 1.1 started. At that time the rules of version 1.0 gave another answer than the expected one for these tests of the list 1.1, by the first rule that was missing:

| Missing | Schemas | Documents |
| --- | ---: | ---: |
| assertions on complex types, `xs:assert` | 94 | 136 |
| names that a wildcard excludes, `notNamespace` and `notQName` | 55 | 165 |
| open content, `xs:openContent` and `xs:defaultOpenContent` | 46 | 114 |
| more in the group `xs:all` | 53 | 75 |
| the new types, such as `xs:dateTimeStamp` and `xs:error` | 44 | 68 |
| IDs: more than one, and with a default value | 47 | 56 |
| assertions on simple types, `xs:assertion` | 40 | 52 |
| other rules | 26 | 58 |
| overrides, `xs:override` | 22 | 57 |
| the facet `explicitTimezone` | 25 | 54 |
| type alternatives, `xs:alternative` | 32 | 43 |
| an error that only 1.1 knows | 19 | 46 |
| regular expressions | 20 | 33 |
| default attributes | 20 | 29 |
| inheritable attributes | 7 | 26 |
| identity constraints that refer to others | 9 | 15 |
| local declarations with a `targetNamespace` | 10 | 14 |
| restriction of content by what it accepts | 14 | 8 |
| ambiguity and extension rules of 1.1 | 7 | 3 |
| several heads of a substitution group | 4 | 6 |
| **All** | 594 | 1058 |

## Rules that are not checked

- **`cos-ct-extends.1.5`** in version 1.0: an extension has to be possible in two steps, from a type near the root of the hierarchy. A type that breaks this rule is accepted. In version 1.1 this rule is checked.
- **`enumeration-required-notation`** for the members of a union, in version 1.0: `NOTATION` itself can be a member, as a test of the suite expects it. Elements, attributes and lists cannot use it. In version 1.1 no member can be `NOTATION` itself.
- **`cos-nonambig`** for very large content models: the search for an ambiguity stops after a number of states that real schemas do not reach. The model is then accepted.
- **`schema-loc`**: a file that is not found is no error, as the standard allows. Only a missing component is an error.
- **`anyURI`**: the general syntax of an address is checked, but not the rules of `http` or of another scheme. The standard asks for this.

The standard also names information that a processor can add to a document (the *post-schema-validation infoset*). A program gets the types, the values, the default values and the errors. It does not get the properties `[validation attempted]`, `[validity]`, `[schema information]`, `[notation]` and the tables of keys and IDs as such.

## Where the standard leaves a choice

- **Names** follow XML 1.0 in its second edition, which the standard names. A later edition allows more characters. In version 1.1 they follow the fifth edition.
- **Unicode categories and blocks** in regular expressions are those of Unicode 4.0.0. Blocks have their names in the standard, or their names in Unicode 4.0.0. In version 1.1 they are those of Unicode 6.0.0, and the older names of blocks stay known.
- **Conditions of type alternatives** in version 1.1 can use the small part of XPath that the standard asks for, and nothing else. The tests of the suite that need more do not count.
- **The root element** needs a declaration or `xsi:type`. When it has none, this is the error `cvc-elt.1`, and the elements in it are checked as far as declarations exist.
- **A year 0** does not exist in version 1.0, as in the second edition. It exists in version 1.1.
- **An `IDREF`** can refer to an ID in a list or in a union.
- **An abstract element** is not a member of its own substitution group.
- **A tree and a text** give the same errors. Their order can differ: for a text they are sorted by their place, and for a tree the errors of keys come last.
