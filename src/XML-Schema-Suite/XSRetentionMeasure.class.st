"
I measure what assertions cost, for docs/speed.md. I write a document with many records and validate it while it is read, and as a tree. The assertion compares two dates of a record. It stands on each record, so only one record is kept at a time, or on the root, so all of them are kept.

	(XSRetentionMeasure records: 20000) run traceCr
"
Class {
	#name : 'XSRetentionMeasure',
	#superclass : 'Object',
	#instVars : [
		'records',
		'file'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'instance creation' }
XSRetentionMeasure class >> records: anInteger [

	^ self new
		  records: anInteger;
		  yourself
]

{ #category : 'private' }
XSRetentionMeasure >> assertions [
	"The same rule at two places, and no rule."

	^ OrderedDictionary new
		  at: 'none' put: { ''. '' };
		  at: 'on each record' put: { '<xs:assert test="end gt start"/>'. '' };
		  at: 'on the root' put: { ''. '<xs:assert test="every $s in shipment satisfies $s/end gt $s/start"/>' };
		  yourself
]

{ #category : 'initialization' }
XSRetentionMeasure >> initialize [

	super initialize.
	records := 20000
]

{ #category : 'running' }
XSRetentionMeasure >> measureStreamFor: anAssociation on: aStream [

	| schema validator time before peak ended |
	schema := self schemaWith: anAssociation value.
	time := self timeOf: [ schema validateFile: file ].
	validator := XSValidator on: schema.
	before := self usedMemory.
	peak := ended := 0.
	validator whenElementEnds: [ :each |
			ended := ended + 1.
			ended \\ (records // 2) = 0 ifTrue: [ peak := peak max: self usedMemory - before ] ].
	validator validateFile: file.
	self
		write: {
				'while reading'.
				anAssociation key.
				time.
				(peak // 1024).
				validator retention peak }
		on: aStream
]

{ #category : 'running' }
XSRetentionMeasure >> measureTreeFor: anAssociation on: aStream [
	"The whole document is in memory before the validation starts."

	| schema time before tree report peak |
	schema := self schemaWith: anAssociation value.
	time := self timeOf: [ schema validateTree: self readTree ].
	before := self usedMemory.
	tree := self readTree.
	report := schema validateTree: tree.
	peak := self usedMemory - before.
	report isValid ifFalse: [ self error: 'The document should be valid' ].
	self
		write: {
				'of a tree'.
				anAssociation key.
				time.
				(peak // 1024).
				'all' }
		on: aStream
]

{ #category : 'private' }
XSRetentionMeasure >> readTree [

	^ file readStreamDo: [ :stream | XMLDOMParser parse: stream upToEnd ]
]

{ #category : 'accessing' }
XSRetentionMeasure >> records: anInteger [
	"Set how many records the document has."

	records := anInteger
]

{ #category : 'running' }
XSRetentionMeasure >> run [
	"Answer a table for each way to validate the same document: the time, the memory that is used most, and what was kept for the assertions."

	file := FileReference newTempFilePrefix: 'shipments' suffix: '.xml'.
	^ [
		  self writeDocument.
		  String streamContents: [ :stream |
				  stream << '| Validation | Assertion | Milliseconds | Memory in KB | Kept nodes and characters |
| --- | --- | ---: | ---: | ---: |
'.
				  self assertions associationsDo: [ :each | self measureStreamFor: each on: stream ].
				  self assertions associationsDo: [ :each | self measureTreeFor: each on: stream ] ] ] ensure: [ file ensureDelete ]
]

{ #category : 'private' }
XSRetentionMeasure >> schemaWith: anArray [

	^ XSSchema
		  fromString:
			  ('<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:element name="shipments"><xs:complexType><xs:sequence><xs:element name="shipment" maxOccurs="unbounded"><xs:complexType><xs:sequence><xs:element name="start" type="xs:date"/><xs:element name="end" type="xs:date"/><xs:element name="note" type="xs:string"/></xs:sequence>{1}</xs:complexType></xs:element></xs:sequence>{2}</xs:complexType></xs:element></xs:schema>'
				   format: anArray)
		  version: '1.1'
]

{ #category : 'private' }
XSRetentionMeasure >> timeOf: aBlock [
	"The best of three, because other programs run too."

	^ ((1 to: 3) collect: [ :each | aBlock timeToRun asMilliSeconds asInteger ]) min
]

{ #category : 'private' }
XSRetentionMeasure >> usedMemory [
	"What is left in both spaces of the memory after a garbage collection, in bytes."

	Smalltalk garbageCollect.
	^ Smalltalk vm oldSpace - Smalltalk vm freeOldSpaceSize + Smalltalk vm youngSpaceSize
]

{ #category : 'private' }
XSRetentionMeasure >> write: anArray on: aStream [

	aStream << '|'.
	anArray do: [ :each | aStream << ' ' << each asString << ' |' ].
	aStream lf
]

{ #category : 'private' }
XSRetentionMeasure >> writeDocument [

	file writeStreamDo: [ :stream |
			stream << '<shipments>'.
			1 to: records do: [ :index |
					stream
						<< '<shipment><start>2026-01-0';
						print: index \\ 9 + 1;
						<< '</start><end>2026-02-01</end><note>parcel ';
						print: index;
						<< '</note></shipment>' ].
			stream << '</shipments>' ]
]
