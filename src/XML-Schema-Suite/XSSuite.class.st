"
I read the description of the tests of W3C for XML Schema, https://github.com/w3c/xsdtests. I know a checkout of them, and answer the tests of its file suite.xml as instances of XSSuiteCase.

The tests are not part of this repository. docs/conformance.md says which commit to fetch.

	(XSSuite in: 'xsdtests' asFileReference) cases size
"
Class {
	#name : 'XSSuite',
	#superclass : 'Object',
	#instVars : [
		'directory',
		'cases'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSSuite class >> in: aFileReference [
	"aFileReference is a checkout of https://github.com/w3c/xsdtests."

	^ self new
		  directory: aFileReference;
		  yourself
]

{ #category : 'private' }
XSSuite >> caseFor: aNode of: aGroup of: aSet in: aFolder [

	^ XSSuiteCase new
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
				    aNode } allSatisfy: [ :each | self holds: each ]) ifTrue: [ self expectedOf: aNode ]);
		  yourself
]

{ #category : 'accessing' }
XSSuite >> cases [
	"All tests, in the order of the suite."

	^ cases ifNil: [ cases := self readCases ]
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

{ #category : 'private' }
XSSuite >> expectedOf: aNode [
	"Answer the expected validity for version 1.0, or nil. An answer for a named version comes before one for all."

	| answers |
	answers := (aNode childrenNamed: 'expected') select: [ :each | self holds: each ].
	answers ifEmpty: [ ^ nil ].
	^ (answers detect: [ :each | each has: 'version' ] ifNone: [ answers first ]) at: 'validity'
]

{ #category : 'private' }
XSSuite >> holds: aNode [
	"Answer whether aNode is for version 1.0. The attribute lists the versions; a processor that has one of them runs the test."

	^ (aNode at: 'version' ifAbsent: [ ^ true ]) substrings anySatisfy: [ :each | self versions includes: each ]
]

{ #category : 'private' }
XSSuite >> linkOf: aNode [

	^ aNode foreignAttributes at: (XSName namespace: 'http://www.w3.org/1999/xlink' localName: 'href')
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
XSSuite >> versions [
	"What this library supports, in the words of the suite."

	^ #( '1.0' 'Unicode_4.0.0' )
]
