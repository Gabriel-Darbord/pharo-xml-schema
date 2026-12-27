"
I am a type that an element gets when a condition about its attributes is true. I come from the element alternative of a schema.

| schema |
schema := XSSchema fromString: '<xs:schema xmlns:xs=""http://www.w3.org/2001/XMLSchema""><xs:element name=""size"" type=""xs:anyType""><xs:alternative test=""@unit"" type=""xs:decimal""/></xs:element></xs:schema>' version: '1.1'.
(schema elementNamed: 'size') typeTable alternatives first
"
Class {
	#name : 'XSTypeAlternative',
	#superclass : 'Object',
	#instVars : [
		'condition',
		'type'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSTypeAlternative class >> condition: anExpression type: aType [

	^ self new setCondition: anExpression type: aType
]

{ #category : 'testing' }
XSTypeAlternative >> accepts: aNode [
	"An error in the condition makes it false, as the standard says. A limit does not: then nobody knows the type."

	condition testAt: aNode variables: Dictionary new ifFailed: [ :rule :sentence |
			rule ifNotNil: [ XSLimitReached signalFor: sentence ].
			^ false ].
	^ true
]

{ #category : 'accessing' }
XSTypeAlternative >> condition [
	"An XSExpression, or nil when I am the last one and need no condition."

	^ condition
]

{ #category : 'testing' }
XSTypeAlternative >> isEquivalentTo: anAlternative [
	"The expressions have to be the same text with the same namespaces, and the types the same type."

	self == anAlternative ifTrue: [ ^ true ].
	^ type == anAlternative type and: [
			  condition isNil
				  ifTrue: [ anAlternative condition isNil ]
				  ifFalse: [ anAlternative condition isNotNil and: [ condition isSameAs: anAlternative condition ] ] ]
]

{ #category : 'printing' }
XSTypeAlternative >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: (condition ifNil: [ 'otherwise' ] ifNotNil: [ condition source ]);
		nextPutAll: ' -> ';
		nextPutAll: type label;
		nextPut: $)
]

{ #category : 'private' }
XSTypeAlternative >> setCondition: anExpression type: aType [

	condition := anExpression.
	type := aType
]

{ #category : 'accessing' }
XSTypeAlternative >> type [

	^ type
]
