"
I am the type double. My values are floats, rounded correctly from the decimal form. There is only one zero and one NaN, and NaN equals itself.
"
Class {
	#name : 'XSDoublePrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'values' }
XSDoublePrimitive >> compare: aValue with: anotherValue [

	(aValue isNaN or: [ anotherValue isNaN ]) ifTrue: [ ^ (aValue isNaN and: [ anotherValue isNaN ]) ifTrue: [ 0 ] ].
	aValue = anotherValue ifTrue: [ ^ 0 ].
	^ aValue < anotherValue
		  ifTrue: [ -1 ]
		  ifFalse: [ 1 ]
]

{ #category : 'reading' }
XSDoublePrimitive >> exponentFrom: aScanner [
	"Answer 0 when there is no exponent, and nil when its number is missing."

	((aScanner skip: $e) or: [ aScanner skip: $E ]) ifFalse: [ ^ 0 ].
	^ (self signFrom: aScanner) in: [ :sign | aScanner unsignedInteger ifNotNil: [ :digits | digits * sign ] ]
]

{ #category : 'accessing' }
XSDoublePrimitive >> facetNames [

	^ self boundFacetNames
]

{ #category : 'reading' }
XSDoublePrimitive >> floatFrom: anInteger exponent: anExponent [
	"Answer the float nearest to anInteger times a power of ten. Numbers that are far outside the range are not computed, because their exponent can have any size."

	| magnitude |
	anInteger = 0 ifTrue: [ ^ 0.0 ].
	magnitude := anInteger numberOfDigits + anExponent.
	magnitude > 400 ifTrue: [ ^ Float infinity ].
	magnitude < -400 ifTrue: [ ^ 0.0 ].
	^ self round: anInteger * (10 raisedTo: anExponent)
]

{ #category : 'values' }
XSDoublePrimitive >> keyFor: aValue [

	^ aValue isNaN
		  ifTrue: [ #NaN ]
		  ifFalse: [ aValue ]
]

{ #category : 'reading' }
XSDoublePrimitive >> round: aNumber [
	"Answer the float nearest to an exact positive number."

	^ aNumber asFloat
]

{ #category : 'reading' }
XSDoublePrimitive >> signFrom: aScanner [

	(aScanner skip: $-) ifTrue: [ ^ -1 ].
	aScanner skip: $+.
	^ 1
]

{ #category : 'reading' }
XSDoublePrimitive >> valueFrom: aString in: aContext [

	| scanner sign whole decimals exponent |
	aString = 'INF' ifTrue: [ ^ Float infinity ].
	aString = '-INF' ifTrue: [ ^ Float negativeInfinity ].
	aString = 'NaN' ifTrue: [ ^ Float nan ].
	scanner := XSLexicalScanner on: aString.
	sign := self signFrom: scanner.
	whole := scanner digitRun.
	decimals := (scanner skip: $.)
		            ifTrue: [ scanner digitRun ]
		            ifFalse: [ '' ].
	(whole isEmpty and: [ decimals isEmpty ]) ifTrue: [ ^ nil ].
	exponent := self exponentFrom: scanner.
	(exponent isNotNil and: [ scanner atEnd ]) ifFalse: [ ^ nil ].
	^ (self floatFrom: (whole , decimals) asInteger exponent: exponent - decimals size) * sign
]
