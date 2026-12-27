"
I change a value into another type: @a cast as xs:date, or xs:date(@a), which is the same but also accepts no value.
"
Class {
	#name : 'XSCastNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'operand',
		'type',
		'context',
		'isOptional'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSCastNode class >> on: aNode to: aSimpleType in: aContext [

	^ self new setOperand: aNode type: aSimpleType context: aContext
]

{ #category : 'private' }
XSCastNode >> beOptional [

	isOptional := true
]

{ #category : 'evaluating' }
XSCastNode >> cast: anAtom [

	self checkNameOf: anAtom.
	^ (XSCaster to: type)
		  context: context;
		  cast: anAtom
]

{ #category : 'private' }
XSCastNode >> checkNameOf: anAtom [
	"A string has no namespaces, so only a literal can become a qualified name."

	(#( 'QName' 'NOTATION' ) includes: type primitive name) ifFalse: [ ^ self ].
	(anAtom primitiveName = type primitive name or: [ operand isStringLiteral ]) ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: 'Only a literal can become a qualified name' ]
]

{ #category : 'evaluating' }
XSCastNode >> evaluateIn: aFocus [

	| atom |
	atom := operand atomIn: aFocus.
	atom ifNil: [
			isOptional ifTrue: [ ^ #(  ) ].
			XSExpressionError signal: 'XPTY0004' because: 'There is no value to cast' ].
	^ { (self cast: atom) }
]

{ #category : 'testing' }
XSCastNode >> isCast [

	^ true
]

{ #category : 'testing' }
XSCastNode >> isInAlternativeProfile [

	^ operand isSimpleOperand
]

{ #category : 'testing' }
XSCastNode >> isSimpleOperand [

	^ operand isSimpleOperand and: [ operand isCast not ]
]

{ #category : 'accessing' }
XSCastNode >> parts [

	^ { operand }
]

{ #category : 'private' }
XSCastNode >> setOperand: aNode type: aSimpleType context: aContext [

	operand := aNode.
	type := aSimpleType.
	context := aContext.
	isOptional := false
]
