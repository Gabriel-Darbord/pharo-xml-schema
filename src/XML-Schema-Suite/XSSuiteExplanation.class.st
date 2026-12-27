"
I explain why some tests of the suite get another answer here than the suite expects. I have a rule or a section of the standard, a sentence of it word by word, and a reason in our own words.

My class has one method for each explanation. I name each test with its key, see XSSuiteCase, so that a new difference in the same group is not hidden.

	XSSuiteExplanation allFor: '1.0'
"
Class {
	#name : 'XSSuiteExplanation',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'sentence',
		'reason',
		'tests'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'version 1.0' }
XSSuiteExplanation class >> addresses [
	<explanation: '1.0'>

	^ self new
		rule: 'anyURI (Datatypes, section 3.2.17)';
		sentence: 'such rules and restrictions are not part of type validity and are not checked by ·minimally conforming· processors';
		reason: 'Every string of the test is a legal value: characters that an address may not have are escaped first, as the standard says. W3C queries one of these tests, see bug 4126.';
		tests: #(
			'MS-DataTypes2006-07-15/anyURI_b006_1356/anyURI_b006_1356/schema'
			'MS-DataTypes2006-07-15/anyURI_a004_1339/anyURI_a004_1339.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> addresses11 [
	<explanation: '1.1'>

	^ self new
		rule: 'anyURI (Datatypes, section 3.3.17)';
		sentence: 'The ·lexical space· of anyURI is the set of finite-length sequences of zero or more characters (as defined in [XML]) that ·match· the Char production from [XML].';
		reason: 'Every string of characters is a legal value. W3C queries this test, see bug 4126.';
		tests: #(
			'MS-DataTypes2006-07-15/anyURI_a004_1339/anyURI_a004_1339.i/instance'
		);
		yourself
]

{ #category : 'accessing' }
XSSuiteExplanation class >> allFor: aString [
	"Answer the explanations for a version of the standard, by the names of their methods. The argument of the pragma explanation: is the version."

	| found |
	found := (Pragma allNamed: #explanation: from: self class to: self class) select: [ :each | each arguments first = aString ].
	^ (found sorted: [ :each | each methodSelector ] ascending) collect: [ :each | self perform: each methodSelector ]
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> blockInTheMiddle [
	<explanation: '1.0'>

	^ self new
		rule: 'cos-equiv-derived-ok-rec.2';
		sentence: 'There is a chain of {substitution group affiliation}s from D to C, that is, either D''s {substitution group affiliation} is C, or D''s {substitution group affiliation}''s {substitution group affiliation} is C, or . . .';
		reason: 'An element in the middle of the chain blocks substitution. The rule only looks at what the head of the group blocks. W3C queries this test, see bug 4680.';
		tests: #(
			'MS-Element2006-07-15/elemZ027_c/elemZ027_c/schema'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> blockInTheMiddle11 [
	<explanation: '1.1'>

	^ self new
		rule: 'cos-equiv-derived-ok-rec.2.1';
		sentence: 'H. {disallowed substitutions} does not contain substitution.';
		reason: 'An element in the middle of the chain blocks substitution. The rule only looks at what the head of the group blocks. W3C queries this test, see bug 4680.';
		tests: #(
			'MS-Element2006-07-15/elemZ027_c/elemZ027_c/schema'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> brokenSchemaDocuments [
	<explanation: '1.0'>

	^ self new
		rule: 'schema documents (section 5.1) of a document';
		sentence: 'It is an error if any such schema document would not be fully valid with respect to a schema corresponding to the Schema for Schemas (normative) (§A)';
		reason: 'The document names a schema that cannot be used: one breaks the schema for schemas, two are not well-formed, and two declare a prefix with an empty address, which namespaces in XML 1.0 forbid. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Additional2006-07-15/addB063/addB063.i/instance'
			'MS-Additional2006-07-15/addB120/addB120.i/instance'
			'MS-Additional2006-07-15/addB124/addB124.i/instance'
			'MS-Additional2006-07-15/addB138/addB138.i/instance'
			'MS-Additional2006-07-15/addB139/addB139.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> brokenSchemaDocuments11 [
	<explanation: '1.1'>

	^ self new
		rule: 'schema documents (section 5.1) of a document';
		sentence: 'It is an error if any such schema document would not be fully valid with respect to a schema corresponding to the Schema for Schema Documents (Structures) (normative) (§A)';
		reason: 'The document names a schema that cannot be used: one breaks the schema for schemas, two are not well-formed, and two declare a prefix with an empty address, which namespaces in XML 1.0 forbid. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Additional2006-07-15/addB063/addB063.i/instance'
			'MS-Additional2006-07-15/addB120/addB120.i/instance'
			'MS-Additional2006-07-15/addB124/addB124.i/instance'
			'MS-Additional2006-07-15/addB138/addB138.i/instance'
			'MS-Additional2006-07-15/addB139/addB139.i/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> charactersAboveFFFF [
	<explanation: '1.0'>

	^ self new
		rule: 'regular expressions (Datatypes, appendix F.1.1)';
		sentence: 'The Cs property identifies "surrogate" characters, which do not occur at the level of the "character abstraction" that XML instance documents operate on.';
		reason: 'The document has a character above U+FFFF, and the pattern allows its category in Unicode 4.0.0. The expected answer looks at the two halves of the character in UTF-16. W3C marks these tests as queried, see bug 4113.';
		tests: #(
			'MS-Regex2006-07-15/reJ11/reJ11.i/instance'
			'MS-Regex2006-07-15/reJ13/reJ13.i/instance'
			'MS-Regex2006-07-15/reJ19/reJ19.i/instance'
			'MS-Regex2006-07-15/reJ21/reJ21.i/instance'
			'MS-Regex2006-07-15/reJ23/reJ23.i/instance'
			'MS-Regex2006-07-15/reJ25/reJ25.i/instance'
			'MS-Regex2006-07-15/reJ29/reJ29.i/instance'
			'MS-Regex2006-07-15/reJ31/reJ31.i/instance'
			'MS-Regex2006-07-15/reJ33/reJ33.i/instance'
			'MS-Regex2006-07-15/reJ35/reJ35.i/instance'
			'MS-Regex2006-07-15/reJ61/reJ61.i/instance'
			'MS-Regex2006-07-15/reJ69/reJ69.i/instance'
			'MS-Regex2006-07-15/reJ75/reJ75.i/instance'
			'MS-Regex2006-07-15/reJ77/reJ77.i/instance'
			'MS-Regex2006-07-15/reS21/reS21.i/instance'
			'MS-Regex2006-07-15/reS42/reS42.i/instance'
			'MS-Regex2006-07-15/reT63/reT63.i/instance'
			'MS-Regex2006-07-15/reT84/reT84.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> charactersAboveFFFF11 [
	<explanation: '1.1'>

	^ self new
		rule: 'regular expressions (Datatypes, appendix G.4.2.2)';
		sentence: 'The Cs property identifies "surrogate" characters, which do not occur at the level of the "character abstraction" that XML instance documents operate on.';
		reason: 'The document has a character above U+FFFF, and the pattern allows its category in Unicode 6.0.0. The expected answer looks at the two halves of the character in UTF-16. W3C marks these tests as queried, see bug 4113.';
		tests: #(
			'MS-Regex2006-07-15/reJ11/reJ11.i/instance'
			'MS-Regex2006-07-15/reJ13/reJ13.i/instance'
			'MS-Regex2006-07-15/reJ19/reJ19.i/instance'
			'MS-Regex2006-07-15/reJ21/reJ21.i/instance'
			'MS-Regex2006-07-15/reJ23/reJ23.i/instance'
			'MS-Regex2006-07-15/reJ25/reJ25.i/instance'
			'MS-Regex2006-07-15/reJ29/reJ29.i/instance'
			'MS-Regex2006-07-15/reJ31/reJ31.i/instance'
			'MS-Regex2006-07-15/reJ33/reJ33.i/instance'
			'MS-Regex2006-07-15/reJ35/reJ35.i/instance'
			'MS-Regex2006-07-15/reJ61/reJ61.i/instance'
			'MS-Regex2006-07-15/reJ69/reJ69.i/instance'
			'MS-Regex2006-07-15/reJ75/reJ75.i/instance'
			'MS-Regex2006-07-15/reJ77/reJ77.i/instance'
			'MS-Regex2006-07-15/reS21/reS21.i/instance'
			'MS-Regex2006-07-15/reS42/reS42.i/instance'
			'MS-Regex2006-07-15/reT63/reT63.i/instance'
			'MS-Regex2006-07-15/reT84/reT84.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> circularRedefinition [
	<explanation: '1.0'>

	^ self new
		rule: 'src-redefine.7.2';
		sentence: 'If it has no such self-reference, then all of the following must be true:';
		reason: 'The schema documents redefine and include each other in a circle, and W3C gives no fixed answer for the schemas. Here the redefinition finds no group to redefine, or the new group is no restriction of the old one. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Schema2006-07-15/schU3/schU3.i/instance'
			'MS-Schema2006-07-15/schU4/schU4.i/instance'
			'MS-Schema2006-07-15/schU5/schU5.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> circularRedefinition11 [
	<explanation: '1.1'>

	^ self new
		rule: 'src-redefine.7.2.1';
		sentence: 'The ·actual value· of its own name attribute plus target namespace successfully ·resolves· to an attribute group definition in S2.';
		reason: 'The schema documents redefine and include each other in a circle, and W3C gives no fixed answer for the schemas. Here the redefinition finds no group to redefine, or the new group is no restriction of the old one. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Schema2006-07-15/schU3/schU3.i/instance'
			'MS-Schema2006-07-15/schU4/schU4.i/instance'
			'MS-Schema2006-07-15/schU5/schU5.i/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> circularUnion [
	<explanation: '1.0'>

	^ self new
		rule: 'cos-no-circular-unions (Datatypes, section 4.1.5)';
		sentence: 'If {variety} is ·union·, then it is an ·error· if {name} and {target namespace} ·match· {name} and {target namespace} of any member of {member type definitions}.';
		reason: 'Two unions have each other as members. The definition of each one needs the other, so neither can be finished. W3C queries this test, see bug 4957.';
		tests: #(
			'MS-SimpleType2006-07-15/ste110/ste110/schema'
			'MS-SimpleType2006-07-15/ste110/ste110.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> circularUnion11 [
	<explanation: '1.1'>

	^ self new
		rule: 'cos-st-restricts.3.3';
		sentence: 'Neither D nor any type ·derived· from it is a member of its own transitive membership.';
		reason: 'Two unions have each other as members. W3C queries this test, see bug 4957.';
		tests: #(
			'MS-SimpleType2006-07-15/ste110/ste110/schema'
			'MS-SimpleType2006-07-15/ste110/ste110.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> controlCharacters [
	<explanation: '1.1'>

	^ self new
		rule: 'versions of XML (section 1.4)';
		sentence: 'conforming implementations of this specification which accept XML input may accept XML 1.0, XML 1.1, or both';
		reason: 'The document is written in XML 1.1 and has a reference to a control character. This library reads XML 1.0 only.';
		tests: #(
			'XmlVersions/xv003/xv003.v01.xml/instance'
			'XmlVersions/xv006/xv006.v01.xml/instance'
			'XmlVersions/xv008/xv008.v01.xml/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> elementInsteadOfChoice [
	<explanation: '1.0'>

	^ self new
		rule: 'rcase-RecurseAsIfGroup';
		sentence: 'a group particle of the variety corresponding to B''s, with {min occurs} and {max occurs} of 1 and with {particles} consisting of a single particle the same as the element declaration must be a ·valid restriction· of the group';
		reason: 'An element with maxOccurs="unbounded" restricts a choice whose member occurs once. The group in the sentence keeps the counts of the element, and they do not fit into those of the member. The suite itself expects that the document of this group is invalid in version 1.0.';
		tests: #(
			'MS-Particles2006-07-15/particlesZ001/particlesZ001/schema'
			'MS-Particles2006-07-15/particlesZ001/particlesZ001.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> elementNextToWildcard [
	<explanation: '1.1'>

	^ self new
		rule: 'cos-nonambig';
		sentence: 'Note: Content models in which an ·element particle· and a ·wildcard particle· ·compete· with each other are not prohibited.';
		reason: 'After three elements m1 the next one fits the element m1 and the wildcard. This is the only problem of the schema in version 1.0, and version 1.1 allows it. The large numbers in maxOccurs are no error.';
		tests: #(
			'MS-Particles2006-07-15/particlesZ033_g/particlesZ033_g/schema'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> emptiableGroupInRestriction [
	<explanation: '1.1'>

	^ self new
		rule: 'cos-content-act-restrict, emptiable content';
		sentence: 'Every sequence of element information items which is ·locally valid· with respect to R is also ·locally valid· with respect to B.';
		reason: 'The base allows nothing at all, because its group has minOccurs="0". It also allows the element a1 alone. The restriction allows these two contents and no other one, although its own element a1 is optional. So it is a restriction in version 1.1.';
		tests: #(
			'MS-Particles2006-07-15/particlesK006/particlesK006/schema'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> formOfMonths [
	<explanation: '1.0'>

	^ self new
		rule: 'gMonth (Datatypes, section 3.2.14.1)';
		sentence: 'The lexical representation for gMonth is the left and right truncated lexical representation for date: --MM.';
		reason: 'The document has the form --MM--. It was a mistake in the first edition of the standard.';
		tests: #(
			'MS-DataTypes2006-07-15/gMonth002_2061/gMonth002_2061.v/instance'
			'MS-DataTypes2006-07-15/gMonth004_2063/gMonth004_2063.v/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> formOfMonths11 [
	<explanation: '1.1'>

	^ self new
		rule: 'gMonth (Datatypes, section 3.3.14)';
		sentence: 'gMonthLexicalRep ::= ''--'' monthFrag timezoneFrag?';
		reason: 'The document has the form --MM--. It was a mistake in the first edition of version 1.0.';
		tests: #(
			'MS-DataTypes2006-07-15/gMonth002_2061/gMonth002_2061.v/instance'
			'MS-DataTypes2006-07-15/gMonth004_2063/gMonth004_2063.v/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> identifiersWithOneParent [
	<explanation: '1.0'>

	^ self new
		rule: 'cvc-id.2 and ID/IDREF Table (section 3.15.5)';
		sentence: 'A set consisting of every element information item for which all of the following are true: . . . it has an attribute information item in its [attributes] or an element information item in its [children] which was ·validated· by the built-in ID simple type definition';
		reason: 'Two elements of the type ID have the same value and the same parent. An ID names the parent. So the set has one member, and the rule only forbids more than one.';
		tests: #(
			'ElemDecl/idconstrdefs00301m/idConstrDefs00301m2_n/instance'
			'MS-Element2006-07-15/elemZ016/elemZ016.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> lateHints [
	<explanation: '1.0'>

	^ self new
		rule: 'schema locations in documents (section 4.3.2)';
		sentence: 'However, it is an error if such an attribute occurs after the first appearance of an element or attribute information item within an element information item initially ·validated· whose [namespace name] it addresses.';
		reason: 'The document names a schema for a namespace after the first element or attribute of that namespace. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Additional2006-07-15/addB156/addB156.i/instance'
			'MS-Additional2006-07-15/addB158/addB158.i/instance'
			'MS-Additional2006-07-15/addB159/addB159.i/instance'
			'MS-Additional2006-07-15/addB161/addB161.i/instance'
			'MS-Additional2006-07-15/addB162/addB162.i/instance'
			'MS-Additional2006-07-15/addB164/addB164.i/instance'
			'MS-Additional2006-07-15/addB166/addB166.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> lateHints11 [
	<explanation: '1.1'>

	^ self new
		rule: 'schema locations in documents (section 4.3.2)';
		sentence: 'Although schema location attributes can occur on any element, and can be processed incrementally as discovered, their effect is essentially global to the ·assessment·.';
		reason: 'The document names a schema for a namespace after the first element or attribute of that namespace. Version 1.0 calls this an error, but version 1.1 no longer has that sentence. The document is valid against all the schemas that it names. W3C queries these tests, see bug 4078.';
		tests: #(
			'MS-Additional2006-07-15/addB159/addB159.i/instance'
			'MS-Additional2006-07-15/addB161/addB161.i/instance'
			'MS-Additional2006-07-15/addB162/addB162.i/instance'
			'MS-Additional2006-07-15/addB164/addB164.i/instance'
			'MS-Additional2006-07-15/addB166/addB166.i/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> laterVersionsOfXML [
	<explanation: '1.0'>

	^ self new
		rule: 'versions of XML (section 1.3)';
		sentence: 'This specification builds on [XML 1.0 (Second Edition)] and [XML-Namespaces].';
		reason: 'The test needs XML 1.1 or the fifth edition of XML 1.0. They allow more characters in names, and XML 1.1 allows control characters as references.';
		tests: #(
			'XmlVersions/xv001/xv001.xsd/schema'
			'XmlVersions/xv004/xv004.xsd/schema'
			'MS-Regex2006-07-15/reZ006i/reZ006i.i/instance'
			'XmlVersions/xv001/xv001.v01.xml/instance'
			'XmlVersions/xv002/xv002.v01.xml/instance'
			'XmlVersions/xv003/xv003.v01.xml/instance'
			'XmlVersions/xv004/xv004.v01.xml/instance'
			'XmlVersions/xv005/xv005.v01.xml/instance'
			'XmlVersions/xv006/xv006.v01.xml/instance'
			'XmlVersions/xv006/xv006.n02.xml/instance'
			'XmlVersions/xv006/xv006.n03.xml/instance'
			'XmlVersions/xv007/xv007.v01.xml/instance'
			'XmlVersions/xv008/xv008.v01.xml/instance'
			'XmlVersions/xv008/xv008.n01.xml/instance'
			'XmlVersions/xv008/xv008.n02.xml/instance'
			'XmlVersions/xv009/xv009.v02.xml/instance'
			'XmlVersions/xv100i/xv100i.i.xml/instance'
			'XmlVersions/xv100c/xv100c.i.xml/instance'
			'XmlVersions/xv100c/xv100c.c.xml/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> lengthNextToMaxLength [
	<explanation: '1.0'>

	^ self new
		rule: 'length-minLength-maxLength.2.2 (Datatypes, section 4.3.1.4)';
		sentence: 'there is type definition from which this one is derived by one or more restriction steps in which maxLength has the same {value} and length is not specified.';
		reason: 'The type has length and maxLength, but no earlier type has maxLength without length. W3C queries this test, see bug 4681.';
		tests: #(
			'MS-Errata102006-07-15/errF001/errF001/schema'
			'MS-Errata102006-07-15/errF001/errF001.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> lengthNextToMaxLength11 [
	<explanation: '1.1'>

	^ self new
		rule: 'length-minLength-maxLength.2.2 (Datatypes, section 4.3.1.4)';
		sentence: 'there is some type definition from which this one is derived by one or more restriction steps in which maxLength has the same {value} and length is not specified.';
		reason: 'The type has length and maxLength, but no earlier type has maxLength without length. W3C queries this test, see bug 4681.';
		tests: #(
			'MS-Errata102006-07-15/errF001/errF001/schema'
			'MS-Errata102006-07-15/errF001/errF001.i/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> missingComponents [
	<explanation: '1.0'>

	^ self new
		rule: 'src-resolve.1';
		sentence: 'For a QName to resolve to a schema component of a specified kind all of the following must be true: That component is a member of the value of the appropriate property of the schema which corresponds to the schema document within which the QName appears';
		reason: 'The schema refers to a component that no document defines. Section 5.3 allows a processor to go on until a document needs the missing component. This library refuses the schema at once, so that a wrong name is found early. For the type xs:error the reason is that only version 1.1 has it.';
		tests: #(
			'Missing/missing001/missing001.xsd/schema'
			'Missing/missing002/missing001.xsd/schema'
			'Missing/missing003/missing003.xsd/schema'
			'Missing/missing006/missing006.xsd/schema'
			'VC/vc014/vc014.xsd/schema'
			'Missing/missing001/missing001.v1.xml/instance'
			'Missing/missing001/missing001.n1.xml/instance'
			'Missing/missing002/missing001.v1.xml/instance'
			'Missing/missing002/missing001.n1.xml/instance'
			'Missing/missing003/missing003.v1.xml/instance'
			'Missing/missing003/missing003.n1.xml/instance'
			'Missing/missing006/missing006.v1.xml/instance'
			'Missing/missing006/missing006.n1.xml/instance'
			'VC/vc014/vc014.v1.xml/instance'
			'VC/vc014/vc014.n1.xml/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> missingImport [
	<explanation: '1.0'>

	^ self new
		rule: 'src-resolve.4';
		sentence: 'The appropriate case among the following must be true:';
		reason: 'A name in the schema refers to a namespace that the schema document does not import. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Additional2006-07-15/addB191/addB191.v/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> missingImport11 [
	<explanation: '1.1'>

	^ self new
		rule: 'src-resolve.4.2.2';
		sentence: 'The ·actual value· of the namespace [attribute] of some <import> element information item contained in the <schema> element information item of that schema document.';
		reason: 'A name in the schema refers to a namespace that the schema document does not import. The library refuses such a schema, so it gives no answer about the document. The suite calls the document invalid.';
		tests: #(
			'MS-Additional2006-07-15/addB191/addB191.v/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> notationWithoutValues [
	<explanation: '1.1'>

	^ self new
		rule: 'enumeration-required-notation (Datatypes, section 3.3.19)';
		sentence: 'only datatypes ·derived· from NOTATION by specifying a value for ·enumeration· can be used to validate literals.';
		reason: 'The schema uses NOTATION without an enumeration, once as the member of a union and once as the type of an attribute. The rule is a constraint on schemas, so this library refuses the schema. The suite is of two minds: simple093 expects that a schema with such a union is invalid, and particlesZ007 that it is valid. In over027 the suite also expects an invalid schema, but it still asks for the answer to a document of it. See issue 12 of the suite.';
		tests: #(
			'MS-Particles2006-07-15/particlesZ007/particlesZ007/schema'
			'MS-Particles2006-07-15/particlesZ007/particlesZ007.i/instance'
			'Override/over027/over027.n01.xml/instance'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> prohibitedAttribute [
	<explanation: '1.0'>

	^ self new
		rule: 'cvc-complex-type.3.2.1';
		sentence: 'There must be an {attribute wildcard}.';
		reason: 'The document has an attribute that the type prohibits. An attribute with use="prohibited" corresponds to nothing at all, and the type has no wildcard. So nothing allows the attribute.';
		tests: #(
			'MS-Attribute2006-07-15/attP031/attP031.i/instance'
		);
		yourself
]

{ #category : 'explanations' }
XSSuiteExplanation class >> substitutesInRestriction [
	<explanation: '1.1'>

	^ self new
		rule: 'cos-content-act-restrict.1';
		sentence: 'Every sequence of element information items which is ·locally valid· with respect to R is also ·locally valid· with respect to B.';
		reason: 'The base has the head of a substitution group, and the restriction has a member of that group. Version 1.0 compares the particles one by one. Version 1.1 compares the sequences of elements, and those of the restriction are all valid in the base. W3C queries these tests, see bugs 4146 and 4147.';
		tests: #(
			'MS-Element2006-07-15/elemZ026/elemZ026/schema'
			'MS-Particles2006-07-15/particlesV020/particlesV020/schema'
		);
		yourself
]

{ #category : 'version 1.0' }
XSSuiteExplanation class >> syntaxOfVersion11 [
	<explanation: '1.0'>

	^ self new
		rule: 'schema documents (section 5.1)';
		sentence: 'It is an error if any such schema document would not be fully valid with respect to a schema corresponding to the Schema for Schemas (normative) (§A)';
		reason: 'The schema uses elements or attributes that only version 1.1 has, such as xs:assert or notQName. The schema for schemas of version 1.0 does not know them. It also does not know the attribute vc:minVersion, with which version 1.1 hides a part of a schema.';
		tests: #(
			'VC/vc001/vc001.xsd/schema'
			'VC/vc002/vc002.xsd/schema'
			'VC/vc024-11/vc024-11.xsd/schema'
			'anyAttribute/s3_10_6ii01/s3_10_6v01s/schema'
			'anyAttribute/s3_10_6ii02/s3_10_6v02s/schema'
			'anyAttribute/s3_10_6ii04/s3_10_6v04s/schema'
			'wildcard/s3_10_1ii08/s3_10_1ii08s/schema'
			'wildcard/s3_10_1ii09/s3_10_1ii09s/schema'
			'VC/vc001/vc001.v1.xml/instance'
			'VC/vc001/vc001.n1.xml/instance'
			'VC/vc002/vc002.v1.xml/instance'
			'VC/vc002/vc002.n1.xml/instance'
			'VC/vc024-11/vc024.v1.xml/instance'
			'VC/vc024-11/vc024.n1.xml/instance'
			'anyAttribute/s3_10_6ii01/s3_10_6v01i/instance'
			'anyAttribute/s3_10_6ii02/s3_10_6v02i/instance'
			'anyAttribute/s3_10_6ii04/s3_10_6v04i/instance'
			'wildcard/s3_10_1ii08/s3_10_1ii08i/instance'
			'wildcard/s3_10_1ii09/s3_10_1ii09i/instance'
		);
		yourself
]

{ #category : 'accessing' }
XSSuiteExplanation >> explains: aCase [

	^ tests includes: aCase key
]

{ #category : 'accessing' }
XSSuiteExplanation >> reason [
	"Why the sentence leads to another answer than the suite expects."

	^ reason
]

{ #category : 'accessing' }
XSSuiteExplanation >> reason: aString [

	reason := aString
]

{ #category : 'accessing' }
XSSuiteExplanation >> rule [
	"The name of a rule or a section of the standard."

	^ rule
]

{ #category : 'accessing' }
XSSuiteExplanation >> rule: aString [

	rule := aString
]

{ #category : 'accessing' }
XSSuiteExplanation >> sentence [
	"A sentence of the standard, word by word."

	^ sentence
]

{ #category : 'accessing' }
XSSuiteExplanation >> sentence: aString [

	sentence := aString
]

{ #category : 'accessing' }
XSSuiteExplanation >> tests [
	"The keys of the tests that I explain."

	^ tests
]

{ #category : 'accessing' }
XSSuiteExplanation >> tests: anArray [

	tests := anArray
]
