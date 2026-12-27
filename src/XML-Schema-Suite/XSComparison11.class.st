"
I give the answers of version 1.1 for the comparison with the Python library xmlschema, see comparison/version11.py in the repository.

Each set of the directory has a schema and a file documents.txt with one document on each line. I write one line for each document into pharo.txt: its name, valid or invalid, the first error, and the type, the attributes and the value of each element. I also check that a text and a tree give the same errors.

	(XSComparison11 in: 'work' asFileReference) run
"
Class {
	#name : 'XSComparison11',
	#superclass : 'XSComparison',
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'private' }
XSComparison11 >> describe: anAssessment [
	"Answer the name, the type, the attributes and the value of an element, with the default values."

	^ String streamContents: [ :stream |
			  stream
				  << anAssessment name localName;
				  nextPut: $:;
				  << (self labelOf: anAssessment type);
				  nextPut: $[;
				  << (' ' join:
							   ((anAssessment attributes select: [ :each | each declaration isNotNil and: [ each name namespace isEmpty ] ]) collect: [
									    :each | each name localName , '=' , (self plain: each value) ]) asArray sort);
				  nextPut: $];
				  << (self plain: anAssessment value) ]
]

{ #category : 'private' }
XSComparison11 >> labelOf: aType [
	"A type without a name gets the one of its base type."

	^ aType name ifNil: [ 'in ' , (self labelOf: aType baseType) ] ifNotNil: [ :name | name localName ]
]

{ #category : 'private' }
XSComparison11 >> plain: aSimpleValue [
	"Answer the value in its canonical form. A character that would disturb the comparison becomes a number."

	aSimpleValue ifNil: [ ^ '' ].
	^ String streamContents: [ :stream |
			  (' ' join: (aSimpleValue atoms collect: [ :each | each string ])) do: [ :each |
					  (each isAlphaNumeric and: [ each asInteger < 128 ]) | ('_.:+-' includes: each)
						  ifTrue: [ stream nextPut: each ]
						  ifFalse: [
								  stream
									  nextPut: $%;
									  << (each asInteger printPaddedWith: $0 to: 2 base: 16) ] ] ]
]

{ #category : 'private' }
XSComparison11 >> rulesOf: aReport [

	^ (aReport problems collect: [ :each | each path asString , ' ' , each rule , ' ' , each reason ]) asBag
]

{ #category : 'running' }
XSComparison11 >> run [
	"Write my answers for the documents of each set."

	self sets do: [ :each | self writeAnswersOf: each for: (XSSchema fromFile: each / 'schema.xsd' version: '1.1') ]
]

{ #category : 'private' }
XSComparison11 >> writeAnswer: aName for: aDocument of: aSchema on: aStream [

	| elements validator report tree |
	elements := OrderedCollection new.
	validator := XSValidator on: aSchema.
	validator whenElementEnds: [ :each | each type ifNotNil: [ elements add: (self describe: each) ] ].
	report := validator validate: aDocument.
	tree := aSchema validateTree: (XMLDOMParser parse: aDocument).
	(self rulesOf: tree) = (self rulesOf: report) ifFalse: [
		self error: ('The tree and the text have different problems: {1}' format: { aName }) ].
	aStream
		<< aName;
		tab;
		<< report outcome;
		tab.
	report problems ifNotEmpty: [ :problems | aStream << (problems first asString copyReplaceAll: String cr with: ' ') ].
	aStream
		tab;
		<< ('|' join: elements);
		lf
]

{ #category : 'running' }
XSComparison11 >> writeAnswersOf: aDirectory for: aSchema [

	(aDirectory / 'pharo.txt')
		ensureDelete;
		writeStreamDo: [ :stream |
				(aDirectory / 'documents.txt') contents linesDo: [ :line |
							| fields |
							fields := String tab split: line.
							self
								writeAnswer: fields first
								for: fields last
								of: aSchema
								on: stream ] ]
]
