"
I am a condition that a complex type or a simple type asks of a document. My expression can use the variable $value, and for a complex type it sees the element with everything inside of it.

(XSAssertion on: (XSExpression on: '$value > 3' in: XSNamespaceContext new variables: #( 'value' ))) isTrueFor: (XSSimpleValue integer: 4)
"
Class {
	#name : 'XSAssertion',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'type'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSAssertion class >> on: anExpression [

	^ self new
		  expression: anExpression;
		  yourself
]

{ #category : 'checking' }
XSAssertion >> check: aNode value: aSimpleValue ifFailed: aBlock [
	"Evaluate me at aNode, or without a current item when aNode is nil. The block gets a rule and a reason. The rule is nil when I am false or when an error stopped me, and else it names why nobody knows my value."

	expression
		testAt: aNode
		variables: (Dictionary with: 'value' -> (aSimpleValue ifNil: [ #(  ) ] ifNotNil: [ aSimpleValue atoms ]))
		ifFailed: [ :rule :sentence |
				aBlock value: rule value: (String streamContents: [ :stream |
						 stream << self label << (rule ifNil: [ ' is not satisfied: ' ] ifNotNil: [ ' could not be evaluated: ' ]) << sentence ]) ]
]

{ #category : 'accessing' }
XSAssertion >> expression [

	^ expression
]

{ #category : 'accessing' }
XSAssertion >> expression: anExpression [

	expression := anExpression
]

{ #category : 'testing' }
XSAssertion >> isTrueFor: aSimpleValue [

	self check: nil value: aSimpleValue ifFailed: [ :rule :reason | ^ false ].
	^ true
]

{ #category : 'accessing' }
XSAssertion >> label [
	"A name for messages to people."

	^ String streamContents: [ :stream |
			  stream << 'The assertion ' << expression source trimBoth printString.
			  type ifNotNil: [ stream << ' of ' << type label ] ]
]

{ #category : 'testing' }
XSAssertion >> needsContent [
	"Answer whether I may look at what is inside of the element."

	^ expression needsContent
]

{ #category : 'printing' }
XSAssertion >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: expression source;
		nextPut: $)
]

{ #category : 'accessing' }
XSAssertion >> type [
	"The complex type that has me. An assertion of a simple type does not know its type."

	^ type
]

{ #category : 'accessing' }
XSAssertion >> type: aType [

	type := aType
]
