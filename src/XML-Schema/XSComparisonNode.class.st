"
I compare every value on my left with every value on my right: = != < <= > >=. I am true as soon as one pair fits.
"
Class {
	#name : 'XSComparisonNode',
	#superclass : 'XSOperatorNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'comparing' }
XSComparisonNode >> compare: anAtom with: anotherAtom [
	"A value without a type takes the type of the other one."

	| first second |
	first := self convert: anAtom for: anotherAtom.
	second := self convert: anotherAtom for: anAtom.
	^ self holdsFor: first and: second
]

{ #category : 'comparing' }
XSComparisonNode >> convert: anAtom for: anotherAtom [

	| type |
	anAtom isUntyped ifFalse: [ ^ anAtom ].
	(anotherAtom isUntyped or: [ anotherAtom isStringLike ]) ifTrue: [ ^ XSSimpleValue string: anAtom value ].
	type := anotherAtom isNumeric
		        ifTrue: [ XSBuiltInTypes11 double ]
		        ifFalse: [
				        {
					        XSBuiltInTypes11 yearMonthDuration.
					        XSBuiltInTypes11 dayTimeDuration }
					        detect: [ :each | anotherAtom type isDerivedFrom: each ]
					        ifNone: [ XSBuiltInTypes11 named: anotherAtom primitiveName ] ].
	^ (XSCaster to: type) cast: anAtom
]

{ #category : 'evaluating' }
XSComparisonNode >> evaluateIn: aFocus [

	^ { (XSSimpleValue boolean: (self isTrueIn: aFocus)) }
]

{ #category : 'comparing' }
XSComparisonNode >> holdsFor: anAtom and: anotherAtom [

	| order |
	(anAtom isSameFamilyAs: anotherAtom) ifFalse: [ anAtom comparisonErrorWith: anotherAtom ].
	(self isEquality or: [ anAtom isOrderedWith: anotherAtom ]) ifFalse: [ anAtom comparisonErrorWith: anotherAtom ].
	order := anAtom orderWith: anotherAtom.
	order ifNil: [ ^ operator = '!=' ].
	operator = '=' ifTrue: [ ^ order = 0 ].
	operator = '!=' ifTrue: [ ^ order ~= 0 ].
	operator = '<' ifTrue: [ ^ order < 0 ].
	operator = '<=' ifTrue: [ ^ order <= 0 ].
	operator = '>' ifTrue: [ ^ order > 0 ].
	^ order >= 0
]

{ #category : 'testing' }
XSComparisonNode >> isEquality [

	^ operator = '=' or: [ operator = '!=' ]
]

{ #category : 'testing' }
XSComparisonNode >> isInAlternativeProfile [

	^ left isSimpleOperand and: [ right isSimpleOperand ]
]

{ #category : 'evaluating' }
XSComparisonNode >> isTrueIn: aFocus [

	| first second |
	first := left atomsIn: aFocus.
	second := right atomsIn: aFocus.
	first do: [ :each |
			second do: [ :other |
					aFocus charge: 1.
					(self compare: each with: other) ifTrue: [ ^ true ] ] ].
	^ false
]
