"
I am one way to read the suite of W3C: a version of the standard, a version of Unicode, and the part of XPath that a type alternative can use.
The suite marks its sets, groups, tests and answers with such words. A processor runs what has one of its words, or no mark at all. So each version of the standard has its own list of tests, with its own answers.
I also know how many tests the list has, and a fingerprint of the list. Both come from comparison/manifest.py, which reads the suite without this library. They were written down before the tests ran, so that no test can leave the list later without being seen.
	XSSuiteVersion v11 tokens
	(XSSuite in: 'xsdtests' asFileReference version: XSSuiteVersion v11) cases size
"
Class {
	#name : 'XSSuiteVersion',
	#superclass : 'Object',
	#instVars : [
		'name',
		'unicode',
		'xpathProfile',
		'schemaCount',
		'documentCount',
		'fingerprint',
		'reasonApart',
		'fileName',
		'earlier'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSSuiteVersion class >> all [

	^ {
		  self v10.
		  self v11 }
]

{ #category : 'instance creation' }
XSSuiteVersion class >> v10 [

	^ self new
		  name: '1.0';
		  unicode: 'Unicode_4.0.0';
		  schemaCount: 14392;
		  documentCount: 25071;
		  fingerprint: '704da13d1e83873096dbd1aea48b0f0a195b27de6a4ed1be96e7d182d2639215';
		  reasonApart: 'only for version 1.1';
		  fileName: 'conformance';
		  yourself
]

{ #category : 'instance creation' }
XSSuiteVersion class >> v11 [

	^ self new
		  name: '1.1';
		  earlier: self v10;
		  unicode: 'Unicode_6.0.0';
		  xpathProfile: 'restricted-xpath-in-CTA';
		  schemaCount: 15333;
		  documentCount: 26287;
		  fingerprint: '40dab70a78149c6b483caf2e1d7897f135e973ca51efc4a27b194a0624de16c6';
		  reasonApart: 'not for version 1.1 with Unicode 6.0.0 and the restricted XPath of type alternatives';
		  fileName: 'conformance-1.1';
		  yourself
]

{ #category : 'accessing' }
XSSuiteVersion >> documentCount [
	"How many document tests count, as another reader found them."

	^ documentCount
]

{ #category : 'initialization' }
XSSuiteVersion >> documentCount: anInteger [

	documentCount := anInteger
]

{ #category : 'accessing' }
XSSuiteVersion >> earlier [
	"The version before me, or nil. The report compares the tests of both."

	^ earlier
]

{ #category : 'initialization' }
XSSuiteVersion >> earlier: aSuiteVersion [

	earlier := aSuiteVersion
]

{ #category : 'accessing' }
XSSuiteVersion >> explanations [
	"The explanations of the answers that differ in my version."

	^ XSSuiteExplanation allFor: name
]

{ #category : 'accessing' }
XSSuiteVersion >> fileName [
	"How the names of the pages with my results begin."

	^ fileName
]

{ #category : 'initialization' }
XSSuiteVersion >> fileName: aString [

	fileName := aString
]

{ #category : 'accessing' }
XSSuiteVersion >> fingerprint [
	"The SHA-256 of the list of tests, as comparison/manifest.py prints it. See XSSuite>>fingerprint."

	^ fingerprint
]

{ #category : 'initialization' }
XSSuiteVersion >> fingerprint: aString [

	fingerprint := aString
]

{ #category : 'testing' }
XSSuiteVersion >> holds: aNode [
	"Answer whether aNode of the suite is for me. Its attribute lists words; a processor that has one of them runs the test."

	^ (aNode at: 'version' ifAbsent: [ ^ true ]) substrings anySatisfy: [ :each | self tokens includes: each ]
]

{ #category : 'accessing' }
XSSuiteVersion >> label [
	"What the title of my results says besides the suite."

	^ earlier ifNil: [ '' ] ifNotNil: [ ' for version ' , name ]
]

{ #category : 'accessing' }
XSSuiteVersion >> name [
	"The version of the standard, as the suite and XSVersion write it."

	^ name
]

{ #category : 'initialization' }
XSSuiteVersion >> name: aString [

	name := aString
]

{ #category : 'printing' }
XSSuiteVersion >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << (', ' join: self tokens) << ')'
]

{ #category : 'accessing' }
XSSuiteVersion >> reasonApart [
	"Why a test without an answer for me does not count."

	^ reasonApart
]

{ #category : 'initialization' }
XSSuiteVersion >> reasonApart: aString [

	reasonApart := aString
]

{ #category : 'accessing' }
XSSuiteVersion >> schemaCount [
	"How many schema tests count, as another reader found them."

	^ schemaCount
]

{ #category : 'initialization' }
XSSuiteVersion >> schemaCount: anInteger [

	schemaCount := anInteger
]

{ #category : 'accessing' }
XSSuiteVersion >> tokens [
	"The words of the suite that hold for me."

	^ {
		  name.
		  unicode.
		  xpathProfile } reject: [ :each | each isNil ]
]

{ #category : 'accessing' }
XSSuiteVersion >> unicode [
	"The version of Unicode, as the suite writes it."

	^ unicode
]

{ #category : 'initialization' }
XSSuiteVersion >> unicode: aString [

	unicode := aString
]

{ #category : 'accessing' }
XSSuiteVersion >> xpathProfile [
	"The part of XPath that a type alternative can use, as the suite writes it. Nil when the version has no type alternatives."

	^ xpathProfile
]

{ #category : 'initialization' }
XSSuiteVersion >> xpathProfile: aString [

	xpathProfile := aString
]
