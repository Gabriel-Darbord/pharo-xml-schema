"
I count the work for one expression. When it needs more steps than my limit, I signal an XSLimitReached. I also keep the time, which does not change during an evaluation.

(XSExpression on: '1 to 1000000000' in: XSNamespaceContext new) itemsFor: nil value: nil
"
Class {
	#name : 'XSEvaluation',
	#superclass : 'Object',
	#instVars : [
		'steps',
		'limit',
		'now'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
XSEvaluation class >> defaultLimit [
	"The steps for one expression at one element."

	^ 1000000
]

{ #category : 'evaluating' }
XSEvaluation >> charge: anInteger [

	steps := steps + anInteger.
	steps > limit ifTrue: [ XSLimitReached signalFor: ('The expression needs more than {1} steps' format: { limit }) ]
]

{ #category : 'initialization' }
XSEvaluation >> initialize [

	super initialize.
	steps := 0.
	limit := self class defaultLimit
]

{ #category : 'accessing' }
XSEvaluation >> limit: anInteger [

	limit := anInteger
]

{ #category : 'accessing' }
XSEvaluation >> now [
	"The current moment, in UTC."

	^ now ifNil: [ now := XSBuiltInTypes11 dateTime typedValueFrom: DateAndTime now asUTC printString ]
]

{ #category : 'accessing' }
XSEvaluation >> now: aSimpleValue [

	now := aSimpleValue
]

{ #category : 'accessing' }
XSEvaluation >> steps [

	^ steps
]
