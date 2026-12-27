"
I choose the type of an element by its attributes. The first alternative with a true condition counts. When there is none, my default counts.

| schema |
schema := XSSchema fromString: '<xs:schema xmlns:xs=""http://www.w3.org/2001/XMLSchema""><xs:element name=""size"" type=""xs:anyType""><xs:alternative test=""@unit"" type=""xs:decimal""/></xs:element></xs:schema>' version: '1.1'.
(schema elementNamed: 'size') typeTable
"
Class {
	#name : 'XSTypeTable',
	#superclass : 'Object',
	#instVars : [
		'alternatives',
		'default'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSTypeTable class >> of: anArray default: anAlternative [

	^ self new setAlternatives: anArray default: anAlternative
]

{ #category : 'selecting' }
XSTypeTable >> alternativeFor: aNode [
	"Answer the alternative that gives aNode its type. The node holds the attributes of an element, and those that it inherits."

	^ alternatives detect: [ :each | each accepts: aNode ] ifNone: [ default ]
]

{ #category : 'accessing' }
XSTypeTable >> alternatives [
	"Those that have a condition, in the order of the schema."

	^ alternatives
]

{ #category : 'accessing' }
XSTypeTable >> default [
	"The alternative for an element that satisfies no condition."

	^ default
]

{ #category : 'testing' }
XSTypeTable >> isEquivalentTo: aTable [

	self == aTable ifTrue: [ ^ true ].
	^ aTable isNotNil and: [
			  aTable alternatives size = alternatives size and: [
					  (default isEquivalentTo: aTable default) and: [
							  alternatives with: aTable alternatives do: [ :a :b | (a isEquivalentTo: b) ifFalse: [ ^ false ] ].
							  true ] ] ]
]

{ #category : 'private' }
XSTypeTable >> setAlternatives: anArray default: anAlternative [

	alternatives := anArray.
	default := anAlternative
]

{ #category : 'accessing' }
XSTypeTable >> types [

	^ (alternatives collect: [ :each | each type ]) copyWith: default type
]
