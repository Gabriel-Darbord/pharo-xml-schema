"
I am a range of integers: 1 to 10.
"
Class {
	#name : 'XSRangeNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'evaluating' }
XSRangeNode >> evaluateIn: aFocus [

	| first last |
	first := self integerOf: left in: aFocus.
	last := self integerOf: right in: aFocus.
	(first isNil or: [ last isNil or: [ first > last ] ]) ifTrue: [ ^ #(  ) ].
	aFocus charge: last - first + 1.
	^ (first to: last) collect: [ :each | XSSimpleValue integer: each ]
]

{ #category : 'evaluating' }
XSRangeNode >> integerOf: aPart in: aFocus [

	| atom |
	atom := aPart atomIn: aFocus.
	atom ifNil: [ ^ nil ].
	atom isUntyped ifTrue: [ atom := (XSCaster to: XSBuiltInTypes11 integer) cast: atom ].
	atom isInteger ifFalse: [ XSExpressionError signal: 'XPTY0004' because: 'A range needs two integers' ].
	^ atom value
]
