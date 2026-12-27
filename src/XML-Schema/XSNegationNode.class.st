"
I am a minus sign before a number.
"
Class {
	#name : 'XSNegationNode',
	#superclass : 'XSExpressionNode',
	#instVars : [
		'operand'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSNegationNode class >> on: aNode [

	^ self new setOperand: aNode
]

{ #category : 'evaluating' }
XSNegationNode >> evaluateIn: aFocus [

	| atom type |
	atom := operand atomIn: aFocus.
	atom ifNil: [ ^ #(  ) ].
	atom isUntyped ifTrue: [ atom := (XSCaster to: XSBuiltInTypes11 double) cast: atom ].
	atom isNumeric ifFalse: [
		XSExpressionError signal: 'XPTY0004' because: ('A value of {1} cannot have a sign' format: { atom type label }) ].
	type := atom isInteger
		        ifTrue: [ XSBuiltInTypes11 integer ]
		        ifFalse: [ XSBuiltInTypes11 named: atom primitiveName ].
	^ { (XSSimpleValue type: type value: atom value negated) }
]

{ #category : 'accessing' }
XSNegationNode >> parts [

	^ { operand }
]

{ #category : 'private' }
XSNegationNode >> setOperand: aNode [

	operand := aNode
]
