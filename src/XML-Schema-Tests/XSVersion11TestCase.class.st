"
My subclasses test the rules of version 1.1. I give them a schema with little to write, and I validate each document from a stream and from a tree: both have to give the same answer.
"
Class {
	#name : 'XSVersion11TestCase',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Version',
	#package : 'XML-Schema-Tests',
	#tag : 'Version'
}

{ #category : 'testing' }
XSVersion11TestCase class >> isAbstract [

	^ self == XSVersion11TestCase
]

{ #category : 'running' }
XSVersion11TestCase >> rulesOf: aDocument in: aSchema [
	"Answer the rules that a document breaks. The stream and the tree have to agree."

	| report tree |
	report := aSchema validate: aDocument.
	tree := aSchema validateTree: (XMLDOMParser parse: aDocument).
	self
		assertCollection: (tree problems collect: [ :each |
					 {
						 each rule.
						 each reason.
						 each path } ])
		hasSameElements: (report problems collect: [ :each |
					 {
						 each rule.
						 each reason.
						 each path } ]).
	^ report problems collect: [ :each | each rule ]
]

{ #category : 'running' }
XSVersion11TestCase >> schema: aString [
	"Answer the schema of version 1.1 with these definitions."

	^ XSSchema fromString: (self sourceWith: aString) version: '1.1'
]

{ #category : 'running' }
XSVersion11TestCase >> schemaRulesOf: aString [
	"Answer the rules that a schema breaks."

	[ self schema: aString ]
		on: XSInvalidSchema
		do: [ :error | ^ (error problems collect: [ :each | each rule ]) asArray ].
	^ #(  )
]

{ #category : 'running' }
XSVersion11TestCase >> sourceWith: aString [

	^ '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema" xmlns:vc="http://www.w3.org/2007/XMLSchema-versioning">' , aString
	  , '</xs:schema>'
]

{ #category : 'running' }
XSVersion11TestCase >> typesOf: aDocument in: aSchema [
	"Answer the label of the type of each element, in the order in which the elements end."

	| validator result |
	result := OrderedCollection new.
	validator := XSValidator on: aSchema.
	validator whenElementEnds: [ :each | result add: each name localName -> each type label ].
	validator validate: aDocument.
	^ result
]
