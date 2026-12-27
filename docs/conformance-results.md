# Results of the test suite of the W3C

The tests write this page, see [conformance](conformance.md). Do not change it by hand.

| Contributor | Schema tests | As expected | Document tests | As expected | Share |
| --- | ---: | ---: | ---: | ---: | ---: |
| IBM | 32 | 27 | 17 | 12 | 79.59 % |
| Microsoft | 9676 | 9671 | 4718 | 4675 | 99.66 % |
| NIST | 3953 | 3953 | 19217 | 19217 | 100.00 % |
| S. Tsao, The Boeing Company + J. Zingoni, University of Bologna | 6 | 6 | 12 | 12 | 100.00 % |
| SUN | 681 | 681 | 929 | 928 | 99.93 % |
| Saxonica | 43 | 33 | 87 | 55 | 67.69 % |
| auto-generated | 1 | 1 | 91 | 91 | 100.00 % |
| **All** | 14392 | 14372 | 25071 | 24990 | 99.74 % |

## anyURI (Datatypes, section 3.2.17)

> such rules and restrictions are not part of type validity and are not checked by ·minimally conforming· processors

Every string of the test is a legal value: characters that an address may not have are escaped first, as the standard says. W3C queries one of these tests, see bug 4126.

- `MS-DataTypes2006-07-15/anyURI_a004_1339/anyURI_a004_1339.i/instance`: expected invalid, here valid
- `MS-DataTypes2006-07-15/anyURI_b006_1356/anyURI_b006_1356/schema`: expected invalid, here valid

## cos-equiv-derived-ok-rec.2

> There is a chain of {substitution group affiliation}s from D to C, that is, either D's {substitution group affiliation} is C, or D's {substitution group affiliation}'s {substitution group affiliation} is C, or . . .

An element in the middle of the chain blocks substitution. The rule only looks at what the head of the group blocks. W3C queries this test, see bug 4680.

- `MS-Element2006-07-15/elemZ027_c/elemZ027_c/schema`: expected invalid, here valid

## cos-no-circular-unions (Datatypes, section 4.1.5)

> If {variety} is ·union·, then it is an ·error· if {name} and {target namespace} ·match· {name} and {target namespace} of any member of {member type definitions}.

Two unions have each other as members. The definition of each one needs the other, so neither can be finished. W3C queries this test, see bug 4957.

- `MS-SimpleType2006-07-15/ste110/ste110/schema`: expected valid, here invalid
- `MS-SimpleType2006-07-15/ste110/ste110.i/instance`: expected invalid, here invalid schema

## cvc-complex-type.3.2.1

> There must be an {attribute wildcard}.

The document has an attribute that the type prohibits. An attribute with use="prohibited" corresponds to nothing at all, and the type has no wildcard. So nothing allows the attribute.

- `MS-Attribute2006-07-15/attP031/attP031.i/instance`: expected valid, here invalid

## cvc-id.2 and ID/IDREF Table (section 3.15.5)

> A set consisting of every element information item for which all of the following are true: . . . it has an attribute information item in its [attributes] or an element information item in its [children] which was ·validated· by the built-in ID simple type definition

Two elements of the type ID have the same value and the same parent. An ID names the parent. So the set has one member, and the rule only forbids more than one.

- `ElemDecl/idconstrdefs00301m/idConstrDefs00301m2_n/instance`: expected invalid, here valid
- `MS-Element2006-07-15/elemZ016/elemZ016.i/instance`: expected invalid, here valid

## gMonth (Datatypes, section 3.2.14.1)

> The lexical representation for gMonth is the left and right truncated lexical representation for date: --MM.

The document has the form --MM--. It was a mistake in the first edition of the standard.

- `MS-DataTypes2006-07-15/gMonth002_2061/gMonth002_2061.v/instance`: expected valid, here invalid
- `MS-DataTypes2006-07-15/gMonth004_2063/gMonth004_2063.v/instance`: expected valid, here invalid

## length-minLength-maxLength.2.2 (Datatypes, section 4.3.1.4)

> there is type definition from which this one is derived by one or more restriction steps in which maxLength has the same {value} and length is not specified.

The type has length and maxLength, but no earlier type has maxLength without length. W3C queries this test, see bug 4681.

- `MS-Errata102006-07-15/errF001/errF001/schema`: expected valid, here invalid
- `MS-Errata102006-07-15/errF001/errF001.i/instance`: expected invalid, here invalid schema

## rcase-RecurseAsIfGroup

> a group particle of the variety corresponding to B's, with {min occurs} and {max occurs} of 1 and with {particles} consisting of a single particle the same as the element declaration must be a ·valid restriction· of the group

An element with maxOccurs="unbounded" restricts a choice whose member occurs once. The group in the sentence keeps the counts of the element, and they do not fit into those of the member. The suite itself expects that the document of this group is invalid in version 1.0.

- `MS-Particles2006-07-15/particlesZ001/particlesZ001/schema`: expected valid, here invalid
- `MS-Particles2006-07-15/particlesZ001/particlesZ001.i/instance`: expected invalid, here invalid schema

## regular expressions (Datatypes, appendix F.1.1)

> The Cs property identifies "surrogate" characters, which do not occur at the level of the "character abstraction" that XML instance documents operate on.

The document has a character above U+FFFF, and the pattern allows its category in Unicode 4.0.0. The expected answer looks at the two halves of the character in UTF-16. W3C marks these tests as queried, see bug 4113.

- `MS-Regex2006-07-15/reJ11/reJ11.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ13/reJ13.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ19/reJ19.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ21/reJ21.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ23/reJ23.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ25/reJ25.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ29/reJ29.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ31/reJ31.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ33/reJ33.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ35/reJ35.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ61/reJ61.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ69/reJ69.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ75/reJ75.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reJ77/reJ77.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reS21/reS21.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reS42/reS42.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reT63/reT63.i/instance`: expected invalid, here valid
- `MS-Regex2006-07-15/reT84/reT84.i/instance`: expected invalid, here valid

## schema documents (section 5.1)

> It is an error if any such schema document would not be fully valid with respect to a schema corresponding to the Schema for Schemas (normative) (§A)

The schema uses elements or attributes that only version 1.1 has, such as xs:assert or notQName. The schema for schemas of version 1.0 does not know them. It also does not know the attribute vc:minVersion, with which version 1.1 hides a part of a schema.

- `VC/vc001/vc001.xsd/schema`: expected valid, here invalid
- `VC/vc001/vc001.v1.xml/instance`: expected valid, here invalid schema
- `VC/vc001/vc001.n1.xml/instance`: expected valid, here invalid schema
- `VC/vc002/vc002.xsd/schema`: expected valid, here invalid
- `VC/vc002/vc002.v1.xml/instance`: expected valid, here invalid schema
- `VC/vc002/vc002.n1.xml/instance`: expected invalid, here invalid schema
- `VC/vc024-11/vc024-11.xsd/schema`: expected valid, here invalid
- `VC/vc024-11/vc024.v1.xml/instance`: expected valid, here invalid schema
- `VC/vc024-11/vc024.n1.xml/instance`: expected valid, here invalid schema
- `anyAttribute/s3_10_6ii01/s3_10_6v01s/schema`: expected valid, here invalid
- `anyAttribute/s3_10_6ii01/s3_10_6v01i/instance`: expected invalid, here invalid schema
- `anyAttribute/s3_10_6ii02/s3_10_6v02s/schema`: expected valid, here invalid
- `anyAttribute/s3_10_6ii02/s3_10_6v02i/instance`: expected invalid, here invalid schema
- `anyAttribute/s3_10_6ii04/s3_10_6v04s/schema`: expected valid, here invalid
- `anyAttribute/s3_10_6ii04/s3_10_6v04i/instance`: expected invalid, here invalid schema
- `wildcard/s3_10_1ii08/s3_10_1ii08s/schema`: expected valid, here invalid
- `wildcard/s3_10_1ii08/s3_10_1ii08i/instance`: expected invalid, here invalid schema
- `wildcard/s3_10_1ii09/s3_10_1ii09s/schema`: expected valid, here invalid
- `wildcard/s3_10_1ii09/s3_10_1ii09i/instance`: expected invalid, here invalid schema

## schema documents (section 5.1) of a document

> It is an error if any such schema document would not be fully valid with respect to a schema corresponding to the Schema for Schemas (normative) (§A)

The document names a schema that cannot be used: one breaks the schema for schemas, two are not well-formed, and two declare a prefix with an empty address, which namespaces in XML 1.0 forbid. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.

- `MS-Additional2006-07-15/addB063/addB063.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB120/addB120.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB124/addB124.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB138/addB138.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB139/addB139.i/instance`: expected invalid, here invalid schema

## schema locations in documents (section 4.3.2)

> However, it is an error if such an attribute occurs after the first appearance of an element or attribute information item within an element information item initially ·validated· whose [namespace name] it addresses.

The document names a schema for a namespace after the first element or attribute of that namespace. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.

- `MS-Additional2006-07-15/addB156/addB156.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB158/addB158.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB159/addB159.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB161/addB161.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB162/addB162.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB164/addB164.i/instance`: expected invalid, here invalid schema
- `MS-Additional2006-07-15/addB166/addB166.i/instance`: expected invalid, here invalid schema

## src-redefine.7.2

> If it has no such self-reference, then all of the following must be true:

The schema documents redefine and include each other in a circle, and W3C gives no fixed answer for the schemas. Here the redefinition finds no group to redefine, or the new group is no restriction of the old one. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.

- `MS-Schema2006-07-15/schU3/schU3.i/instance`: expected invalid, here invalid schema
- `MS-Schema2006-07-15/schU4/schU4.i/instance`: expected invalid, here invalid schema
- `MS-Schema2006-07-15/schU5/schU5.i/instance`: expected invalid, here invalid schema

## src-resolve.1

> For a QName to resolve to a schema component of a specified kind all of the following must be true: That component is a member of the value of the appropriate property of the schema which corresponds to the schema document within which the QName appears

The schema refers to a component that no document defines. Section 5.3 allows a processor to go on until a document needs the missing component. This library refuses the schema at once, so that a wrong name is found early. For the type xs:error the reason is that only version 1.1 has it.

- `Missing/missing001/missing001.xsd/schema`: expected valid, here invalid
- `Missing/missing001/missing001.v1.xml/instance`: expected valid, here invalid schema
- `Missing/missing001/missing001.n1.xml/instance`: expected invalid, here invalid schema
- `Missing/missing002/missing001.xsd/schema`: expected valid, here invalid
- `Missing/missing002/missing001.v1.xml/instance`: expected valid, here invalid schema
- `Missing/missing002/missing001.n1.xml/instance`: expected valid, here invalid schema
- `Missing/missing003/missing003.xsd/schema`: expected valid, here invalid
- `Missing/missing003/missing003.v1.xml/instance`: expected valid, here invalid schema
- `Missing/missing003/missing003.n1.xml/instance`: expected invalid, here invalid schema
- `Missing/missing006/missing006.xsd/schema`: expected valid, here invalid
- `Missing/missing006/missing006.v1.xml/instance`: expected valid, here invalid schema
- `Missing/missing006/missing006.n1.xml/instance`: expected invalid, here invalid schema
- `VC/vc014/vc014.xsd/schema`: expected valid, here invalid
- `VC/vc014/vc014.v1.xml/instance`: expected valid, here invalid schema
- `VC/vc014/vc014.n1.xml/instance`: expected invalid, here invalid schema

## src-resolve.4

> The appropriate case among the following must be true:

A name in the schema refers to a namespace that the schema document does not import. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.

- `MS-Additional2006-07-15/addB191/addB191.v/instance`: expected invalid, here invalid schema

## versions of XML (section 1.3)

> This specification builds on [XML 1.0 (Second Edition)] and [XML-Namespaces].

The test needs XML 1.1 or the fifth edition of XML 1.0. They allow more characters in names, and XML 1.1 allows control characters as references.

- `MS-Regex2006-07-15/reZ006i/reZ006i.i/instance`: expected valid, here invalid
- `XmlVersions/xv001/xv001.xsd/schema`: expected valid, here invalid
- `XmlVersions/xv001/xv001.v01.xml/instance`: expected valid, here invalid schema
- `XmlVersions/xv002/xv002.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv003/xv003.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv004/xv004.xsd/schema`: expected valid, here invalid
- `XmlVersions/xv004/xv004.v01.xml/instance`: expected valid, here invalid schema
- `XmlVersions/xv005/xv005.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv006/xv006.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv006/xv006.n02.xml/instance`: expected invalid, here valid
- `XmlVersions/xv006/xv006.n03.xml/instance`: expected invalid, here valid
- `XmlVersions/xv007/xv007.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv008/xv008.v01.xml/instance`: expected valid, here invalid
- `XmlVersions/xv008/xv008.n01.xml/instance`: expected invalid, here valid
- `XmlVersions/xv008/xv008.n02.xml/instance`: expected invalid, here valid
- `XmlVersions/xv009/xv009.v02.xml/instance`: expected valid, here invalid
- `XmlVersions/xv100i/xv100i.i.xml/instance`: expected valid, here invalid
- `XmlVersions/xv100c/xv100c.i.xml/instance`: expected valid, here invalid
- `XmlVersions/xv100c/xv100c.c.xml/instance`: expected valid, here invalid

