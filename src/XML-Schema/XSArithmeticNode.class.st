"
I am an operator between numbers, or between dates and durations: + - * div idiv mod. A value without a type counts as a double.
"
Class {
	#name : 'XSArithmeticNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'numbers' }
XSArithmeticNode class >> roundHalfUp: aNumber [
	"A number half way between two integers goes to the greater one."

	^ (aNumber + (1 / 2)) floor
]

{ #category : 'dates' }
XSArithmeticNode >> amountOf: anAtom [

	^ (self isMonthDuration: anAtom)
		  ifTrue: [ anAtom value months ]
		  ifFalse: [ anAtom value seconds ]
]

{ #category : 'evaluating' }
XSArithmeticNode >> apply: anAtom to: anotherAtom [

	^ (anAtom isNumeric and: [ anotherAtom isNumeric ])
		  ifTrue: [ self calculate: anAtom with: anotherAtom ]
		  ifFalse: [ self calculateTime: anAtom with: anotherAtom ]
]

{ #category : 'numbers' }
XSArithmeticNode >> calculate: anAtom with: anotherAtom [
	"Of two kinds of numbers, the less exact one gives the kind of the result."

	| first second primitive result |
	primitive := anAtom type primitive.
	primitive rank < anotherAtom type primitive rank ifTrue: [ primitive := anotherAtom type primitive ].
	first := primitive rounded: anAtom value.
	second := primitive rounded: anotherAtom value.
	operator = 'idiv' ifTrue: [ ^ XSSimpleValue integer: (self wholeQuotientOf: first and: second) ].
	result := primitive rank = 1
		          ifTrue: [ self exact: first with: second ]
		          ifFalse: [ self inexact: first with: second ].
	result := primitive rounded: result.
	(primitive rank = 1 and: [ operator ~= 'div' and: [ anAtom isInteger and: [ anotherAtom isInteger ] ] ]) ifTrue: [
		^ XSSimpleValue integer: result ].
	^ XSSimpleValue type: (XSBuiltInTypes11 named: primitive name) value: result
]

{ #category : 'dates' }
XSArithmeticNode >> calculateTime: anAtom with: anotherAtom [
	"Dates and durations. A duration has only months or only seconds here."

	(self isUnitDuration: anotherAtom) ifTrue: [
			(self isMoment: anAtom) ifTrue: [ ^ self move: anAtom by: anotherAtom with: anotherAtom ].
			(self isUnitDuration: anAtom) ifTrue: [ ^ self combine: anAtom with: anotherAtom ] ].
	(operator = '+' and: [ (self isUnitDuration: anAtom) and: [ self isMoment: anotherAtom ] ]) ifTrue: [
		^ self move: anotherAtom by: anAtom with: anotherAtom ].
	(operator = '-' and: [ (self isMoment: anAtom) and: [ anAtom primitiveName = anotherAtom primitiveName ] ]) ifTrue: [
		^ XSSimpleValue dayTimeDuration: anAtom value secondsOnTimeline - anotherAtom value secondsOnTimeline ].
	((self isUnitDuration: anAtom) and: [ anotherAtom isNumeric and: [ operator = '*' or: [ operator = 'div' ] ] ]) ifTrue: [
		^ self scale: anAtom by: anotherAtom ].
	(operator = '*' and: [ anAtom isNumeric and: [ self isUnitDuration: anotherAtom ] ]) ifTrue: [
		^ self scale: anotherAtom by: anAtom ].
	^ self refuse: anAtom with: anotherAtom
]

{ #category : 'dates' }
XSArithmeticNode >> combine: anAtom with: anotherAtom [
	"Two durations with the same unit."

	(anAtom isOrderedWith: anotherAtom) ifFalse: [ self refuse: anAtom with: anotherAtom ].
	operator = '+' ifTrue: [ ^ self duration: (self amountOf: anAtom) + (self amountOf: anotherAtom) like: anAtom ].
	operator = '-' ifTrue: [ ^ self duration: (self amountOf: anAtom) - (self amountOf: anotherAtom) like: anAtom ].
	operator = 'div' ifFalse: [ self refuse: anAtom with: anotherAtom ].
	(self amountOf: anotherAtom) = 0 ifTrue: [ XSExpressionError signal: 'FOAR0001' because: 'A division by zero' ].
	^ XSSimpleValue decimal: ((XSPrimitive named: 'decimal') rounded: (self amountOf: anAtom) / (self amountOf: anotherAtom))
]

{ #category : 'dates' }
XSArithmeticNode >> duration: aNumber like: anAtom [

	^ (self isMonthDuration: anAtom)
		  ifTrue: [ XSSimpleValue yearMonthDuration: (self class roundHalfUp: aNumber) ]
		  ifFalse: [ XSSimpleValue dayTimeDuration: aNumber ]
]

{ #category : 'evaluating' }
XSArithmeticNode >> evaluateIn: aFocus [

	| first second |
	first := left atomIn: aFocus.
	second := right atomIn: aFocus.
	(first isNil or: [ second isNil ]) ifTrue: [ ^ #(  ) ].
	^ { (self apply: (self numberFrom: first) to: (self numberFrom: second)) }
]

{ #category : 'numbers' }
XSArithmeticNode >> exact: aNumber with: anotherNumber [
	"Calculate with integers and decimals. The size of the numbers has a limit."

	| result |
	(#( 'div' 'mod' ) includes: operator) & (anotherNumber = 0) ifTrue: [
		XSExpressionError signal: 'FOAR0001' because: 'A division by zero' ].
	result := operator = 'mod'
		          ifTrue: [ aNumber - (anotherNumber * (aNumber / anotherNumber) truncated) ]
		          ifFalse: [ aNumber perform: self selector with: anotherNumber ].
	result numerator highBitOfMagnitude + result denominator highBit > self greatestSize ifTrue: [
		XSLimitReached signalFor: 'A number in the expression becomes too long' ].
	^ result
]

{ #category : 'numbers' }
XSArithmeticNode >> exactFrom: aNumber [

	^ aNumber isFloat
		  ifTrue: [ aNumber asTrueFraction ]
		  ifFalse: [ aNumber ]
]

{ #category : 'numbers' }
XSArithmeticNode >> greatestSize [
	"The bits of an exact number."

	^ 10000
]

{ #category : 'numbers' }
XSArithmeticNode >> inexact: aFloat with: anotherFloat [
	"Calculate as IEEE 754 says: a division by zero has an infinite result."

	operator = 'mod' ifTrue: [ ^ self remainderOf: aFloat and: anotherFloat ].
	(operator = 'div' and: [ anotherFloat isZero ]) ifFalse: [ ^ aFloat perform: self selector with: anotherFloat ].
	(aFloat isNaN or: [ aFloat isZero ]) ifTrue: [ ^ Float nan ].
	^ aFloat signBit = anotherFloat signBit
		  ifTrue: [ Float infinity ]
		  ifFalse: [ Float infinity negated ]
]

{ #category : 'dates' }
XSArithmeticNode >> isMoment: anAtom [

	^ #( 'dateTime' 'date' 'time' ) includes: anAtom primitiveName
]

{ #category : 'dates' }
XSArithmeticNode >> isMonthDuration: anAtom [

	^ anAtom type isDerivedFrom: XSBuiltInTypes11 yearMonthDuration
]

{ #category : 'dates' }
XSArithmeticNode >> isUnitDuration: anAtom [

	^ (self isMonthDuration: anAtom) or: [ anAtom type isDerivedFrom: XSBuiltInTypes11 dayTimeDuration ]
]

{ #category : 'dates' }
XSArithmeticNode >> move: aMoment by: aDuration with: aRightOperand [
	"The time of a day has no months."

	| duration |
	(operator = '+' or: [ operator = '-' ]) ifFalse: [ self refuse: aMoment with: aRightOperand ].
	(aMoment primitiveName = 'time' and: [ self isMonthDuration: aDuration ]) ifTrue: [ self refuse: aMoment with: aRightOperand ].
	duration := operator = '+'
		            ifTrue: [ aDuration value ]
		            ifFalse: [ XSDuration months: aDuration value months negated seconds: aDuration value seconds negated ].
	^ XSSimpleValue type: (XSBuiltInTypes11 named: aMoment primitiveName) value: (aMoment value plus: duration)
]

{ #category : 'evaluating' }
XSArithmeticNode >> numberFrom: anAtom [

	^ anAtom isUntyped
		  ifTrue: [ (XSCaster to: XSBuiltInTypes11 double) cast: anAtom ]
		  ifFalse: [ anAtom ]
]

{ #category : 'evaluating' }
XSArithmeticNode >> refuse: anAtom with: anotherAtom [

	^ XSExpressionError signal: 'XPTY0004' because: ('The operator {1} does not exist for {2} and {3}' format: {
				   operator.
				   anAtom type label.
				   anotherAtom type label })
]

{ #category : 'numbers' }
XSArithmeticNode >> remainderOf: aFloat and: anotherFloat [
	"The remainder has the sign of the first number."

	| result |
	(aFloat isNaN or: [ aFloat isInfinite or: [ anotherFloat isNaN or: [ anotherFloat isZero ] ] ]) ifTrue: [ ^ Float nan ].
	(anotherFloat isInfinite or: [ aFloat isZero ]) ifTrue: [ ^ aFloat ].
	result := aFloat asTrueFraction - (anotherFloat asTrueFraction * (aFloat asTrueFraction / anotherFloat asTrueFraction) truncated).
	^ result = 0
		  ifTrue: [
				  aFloat signBit = 1
					  ifTrue: [ -0.0 ]
					  ifFalse: [ 0.0 ] ]
		  ifFalse: [ result asFloat ]
]

{ #category : 'dates' }
XSArithmeticNode >> scale: aDuration by: aNumber [

	| factor |
	factor := aNumber value.
	(factor isFloat and: [ factor isNaN ]) ifTrue: [ XSExpressionError signal: 'FOCA0005' because: 'NaN is no factor for a duration' ].
	(factor isFloat and: [ factor isInfinite ]) ifTrue: [
			operator = 'div' ifTrue: [ ^ self duration: 0 like: aDuration ].
			XSExpressionError signal: 'FODT0002' because: 'The duration becomes too long' ].
	factor := self exactFrom: factor.
	operator = 'div' ifTrue: [
			factor = 0 ifTrue: [ XSExpressionError signal: 'FODT0002' because: 'A duration divided by zero' ].
			factor := 1 / factor ].
	^ self duration: (self amountOf: aDuration) * factor like: aDuration
]

{ #category : 'numbers' }
XSArithmeticNode >> selector [

	operator = 'div' ifTrue: [ ^ #/ ].
	^ operator asSymbol
]

{ #category : 'numbers' }
XSArithmeticNode >> wholeQuotientOf: aNumber and: anotherNumber [

	anotherNumber isZero ifTrue: [ XSExpressionError signal: 'FOAR0001' because: 'A division by zero' ].
	(aNumber isFloat and: [ aNumber isNaN or: [ aNumber isInfinite or: [ anotherNumber isNaN ] ] ]) ifTrue: [
		XSExpressionError signal: 'FOAR0002' because: 'The result is not a number' ].
	(anotherNumber isFloat and: [ anotherNumber isInfinite ]) ifTrue: [ ^ 0 ].
	^ ((self exactFrom: aNumber) / (self exactFrom: anotherNumber)) truncated
]
