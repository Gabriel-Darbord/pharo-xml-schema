"
I explain why some tests of the suite get another answer here than the suite expects. I have a rule or a section of the standard, a sentence of it word by word, and a reason in our own words.

My class has one method for each explanation. I name each test with its key, see XSSuiteCase, so that a new difference in the same group is not hidden.

	XSSuiteExplanation all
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

{ #category : 'explanations' }
XSSuiteExplanation class >> addresses [
	<explanation>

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
XSSuiteExplanation class >> addressesOfFiles [
	<explanation>

	^ self new
		rule: 'sch-props-correct.2';
		sentence: 'Each of the {type definitions}, {element declarations}, {attribute group definitions}, {model group definitions} and {notation declarations} must not contain two or more schema components with the same {name} and {target namespace}.';
		reason: 'Two addresses of the same file differ in small and capital letters. The test expects that they are one address. Here they are two, so the document is read twice. On a file system that tells such letters apart, the second file does not exist and the answer is the expected one.';
		tests: #(
			'MS-Schema2006-07-15/schZ012_b/schZ012_b/schema'
			'MS-Schema2006-07-15/schZ012_c/schZ012_c/schema'
		);
		yourself
]

{ #category : 'accessing' }
XSSuiteExplanation class >> all [
	"Answer the explanations of all my methods with the pragma explanation, by their names."

	| found |
	found := Pragma allNamed: #explanation from: self class to: self class.
	^ (found sorted: [ :each | each methodSelector ] ascending) collect: [ :each | self perform: each methodSelector ]
]

{ #category : 'explanations' }
XSSuiteExplanation class >> blockInTheMiddle [
	<explanation>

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
XSSuiteExplanation class >> charactersAboveFFFF [
	<explanation>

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
XSSuiteExplanation class >> circularUnion [
	<explanation>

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
XSSuiteExplanation class >> elementInsteadOfChoice [
	<explanation>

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
XSSuiteExplanation class >> emptyPath [
	<explanation>

	^ self new
		rule: 'c-selector-xpath.2.1';
		sentence: 'Selector ::= Path ( ''|'' Path )*';
		reason: 'The path of a selector is empty. The grammar needs at least one step.';
		tests: #(
			'MS-Additional2006-07-15/addB194/addB194/schema'
		);
		yourself
]

{ #category : 'accessing' }
XSSuiteExplanation class >> for: aCase [
	"Answer the explanation of the different answer to this test, or nil."

	^ self all detect: [ :each | each explains: aCase ] ifNone: [ nil ]
]

{ #category : 'explanations' }
XSSuiteExplanation class >> formOfMonths [
	<explanation>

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
XSSuiteExplanation class >> identifiersWithOneParent [
	<explanation>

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
XSSuiteExplanation class >> laterVersionsOfXML [
	<explanation>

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

{ #category : 'explanations' }
XSSuiteExplanation class >> lengthNextToMaxLength [
	<explanation>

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
XSSuiteExplanation class >> missingComponents [
	<explanation>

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
XSSuiteExplanation class >> prohibitedAttribute [
	<explanation>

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
XSSuiteExplanation class >> syntaxOfVersion11 [
	<explanation>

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
