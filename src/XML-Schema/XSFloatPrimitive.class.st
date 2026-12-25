"
I am the type float. My values are floats that a number with 32 bits can hold. A literal is rounded once, from its exact value.
"
Class {
	#name : 'XSFloatPrimitive',
	#superclass : 'XSDoublePrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'reading' }
XSFloatPrimitive >> round: aNumber [
	"Round once, to 24 bits, or to fewer when the number is so small that its last bit has the value 2 to the -149. A number half way between two floats goes to the even one."

	| exponent scaled mantissa rest |
	exponent := aNumber numerator highBit - aNumber denominator highBit - 24.
	aNumber >= (2 raisedTo: exponent + 24) ifTrue: [ exponent := exponent + 1 ].
	exponent := exponent max: -149.
	scaled := aNumber / (2 raisedTo: exponent).
	mantissa := scaled floor.
	rest := scaled - mantissa.
	(rest > (1 / 2) or: [ rest = (1 / 2) and: [ mantissa odd ] ]) ifTrue: [ mantissa := mantissa + 1 ].
	mantissa highBit + exponent > 128 ifTrue: [ ^ Float infinity ].
	^ mantissa asFloat timesTwoPower: exponent
]
