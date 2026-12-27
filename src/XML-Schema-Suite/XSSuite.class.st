"
I read the description of the tests of W3C for XML Schema, https://github.com/w3c/xsdtests. I know a checkout of them, and answer the tests of its file suite.xml as instances of XSSuiteCase.
The suite holds the tests of two versions of the standard, and one test can have another answer for each. So I always read it for one version, see XSSuiteVersion.
The tests are not part of this repository. docs/conformance.md says which commit to fetch.
	(XSSuite in: 'xsdtests' asFileReference version: XSSuiteVersion v11) cases size
"
Class {
	#name : 'XSSuite',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'cases',
		'version',
		'earlierAnswers'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSSuite class >> in: aFileReference version: aSuiteVersion [
	"aFileReference is a checkout of https://github.com/w3c/xsdtests."

	^ self new
		  directory: aFileReference;
		  version: aSuiteVersion;
		  yourself
]

{ #category : 'private' }
XSSuite >> caseFor: aNode of: aGroup of: aSet in: aFolder [

	^ XSSuiteCase new
		  version: version;
		  set: (aSet at: 'name');
		  contributor: (aSet at: 'contributor');
		  group: (aGroup at: 'name');
		  name: (aNode at: 'name');
		  kind: (aNode localName allButLast: 4);
		  documents: (self documentsOf: aNode in: aFolder);
		  status: ((aNode childNamed: 'current') ifNotNil: [ :current | current at: 'status' ] ifNil: [ 'none' ]);
		  expected: (({
				    aSet.
				    aGroup.
				    aNode } allSatisfy: [ :each | version holds: each ]) ifTrue: [ self expectedOf: aNode ]);
		  yourself
]

{ #category : 'accessing' }
XSSuite >> cases [
	"All tests, in the order of the suite."

	^ cases ifNil: [ cases := self readCases ]
]

{ #category : 'accessing' }
XSSuite >> changedCases [
	"The tests that count for both versions, with another answer for each."

	^ self countedCases select: [ :each | (self earlierAnswers at: each key ifAbsent: [ each expected ]) ~= each expected ]
]

{ #category : 'accessing' }
XSSuite >> countedCases [
	"The tests that have to give the expected answer."

	^ self cases reject: [ :each | each isApart ]
]

{ #category : 'accessing' }
XSSuite >> directory [

	^ directory
]

{ #category : 'accessing' }
XSSuite >> directory: aFileReference [

	directory := aFileReference
]

{ #category : 'private' }
XSSuite >> documentsOf: aNode in: aFolder [
	"Answer the paths of the documents, relative to the directory of the suite."

	^ aNode children
		  select: [ :each | #( 'schemaDocument' 'instanceDocument' ) includes: each localName ]
		  thenCollect: [ :each | XSUri resolve: (self linkOf: each) against: aFolder , '/' ]
]

{ #category : 'accessing' }
XSSuite >> earlierAnswers [
	"The expected answers of the version before mine, by the names of the tests that count there. Empty when there is no version before mine."

	^ earlierAnswers ifNil: [
			  earlierAnswers := Dictionary new.
			  version earlier ifNotNil: [ :earlier |
				  (self class in: directory version: earlier) countedCases do: [ :each | earlierAnswers at: each key put: each expected ] ].
			  earlierAnswers ]
]

{ #category : 'private' }
XSSuite >> expectedOf: aNode [
	"Answer the expected validity for my version, or nil. An answer for a named version comes before one for all."

	| answers |
	answers := (aNode childrenNamed: 'expected') select: [ :each | version holds: each ].
	answers ifEmpty: [ ^ nil ].
	^ (answers detect: [ :each | each has: 'version' ] ifNone: [ answers first ]) at: 'validity'
]

{ #category : 'accessing' }
XSSuite >> fingerprint [
	"The SHA-256 of the names and answers of all tests that count, one in a line. It changes when a test comes, goes, or has another answer."

	^ (SHA256 hashMessage: (String streamContents: [ :stream |
				    self countedCases do: [ :each |
						    (stream << each key << ' ')
							    << each expected;
							    lf ] ]) utf8Encoded) hex
]

{ #category : 'accessing' }
XSSuite >> goneCases [
	"The names of the tests that count only for the version before mine."

	| known |
	known := self countedCases collect: [ :each | each key ] as: Set.
	^ (self earlierAnswers keys reject: [ :each | known includes: each ]) sorted
]

{ #category : 'private' }
XSSuite >> linkOf: aNode [

	^ aNode foreignAttributes at: (XSName namespace: 'http://www.w3.org/1999/xlink' localName: 'href')
]

{ #category : 'accessing' }
XSSuite >> newCases [
	"The tests that count for my version and not for the one before it."

	^ self countedCases reject: [ :each | self earlierAnswers includesKey: each key ]
]

{ #category : 'reading' }
XSSuite >> readCases [

	| found |
	found := OrderedCollection new.
	(self rootOf: 'suite.xml') withAllDo: [ :node |
		node localName = 'testSetRef' ifTrue: [ self readSet: (self linkOf: node) into: found ] ].
	^ found asArray
]

{ #category : 'reading' }
XSSuite >> readGroup: aGroup of: aSet in: aFolder into: aCollection [
	"The schema of a group also serves the documents of the group."

	| schemaCase |
	schemaCase := nil.
	aGroup children do: [ :node |
			(#( 'schemaTest' 'instanceTest' ) includes: node localName) ifTrue: [
					| case |
					case := self
						        caseFor: node
						        of: aGroup
						        of: aSet
						        in: aFolder.
					case isSchema
						ifTrue: [ schemaCase := case ]
						ifFalse: [ case schemaCase: schemaCase ].
					aCollection add: case ] ]
]

{ #category : 'reading' }
XSSuite >> readSet: aString into: aCollection [

	| root folder |
	root := self rootOf: aString.
	folder := aString copyUpToLast: $/.
	root children do: [ :group |
			group localName = 'testGroup' ifTrue: [
					self
						readGroup: group
						of: root
						in: folder
						into: aCollection ] ]
]

{ #category : 'private' }
XSSuite >> rootOf: aString [
	"Answer the root node of the file aString of the suite."

	^ (directory resolveString: aString) binaryReadStreamDo: [ :stream | XSNodeReader read: stream contents ]
]

{ #category : 'accessing' }
XSSuite >> version [

	^ version
]

{ #category : 'initialization' }
XSSuite >> version: aSuiteVersion [

	version := aSuiteVersion
]
