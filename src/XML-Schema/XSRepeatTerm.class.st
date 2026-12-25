"
I am the term that accepts my body between min and max times. A max of nil means without limit.

I am made with XSTerm>>from:to:, which simplifies the counts where the language stays the same. When my body accepts the empty sequence my min is 0, since empty turns can always be added.

	(XSLeafTerm on: 1) from: 2 to: 1000000
"
Class {
	#name : 'XSRepeatTerm',
	#superclass : 'XSTerm',
	#instVars : [
		'body',
		'min',
		'max'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'instance creation' }
XSRepeatTerm class >> body: aTerm min: min max: max [

	^ self new setBody: aTerm min: min max: max
]

{ #category : 'accessing' }
XSRepeatTerm >> body [

	^ body
]

{ #category : 'private' }
XSRepeatTerm >> canRepeatFrom: least to: most [
	"The counts min to max, repeated i times, cover the numbers from i * min to i * max. They can be folded into one count when no gap is left between i and i + 1, for every i in question."

	least = most ifTrue: [ ^ true ].
	max ifNil: [ ^ min <= 1 or: [ least > 0 ] ].
	^ least > 0
		  ifTrue: [ least + 1 * min <= (least * max + 1) ]
		  ifFalse: [ min <= 1 ]
]

{ #category : 'matching' }
XSRepeatTerm >> endsFrom: start in: aSpans [

	min > 0 ifTrue: [
			^ (min = max or: [ min = 1 and: [ max isNil ] ])
				  ifTrue: [ self halves endsFrom: start in: aSpans ]
				  ifFalse: [ ((body from: min to: min) then: (body from: 0 to: (max ifNotNil: [ max - min ]))) endsFrom: start in: aSpans ] ].
	max ifNil: [ ^ aSpans closureOf: body from: start ].
	max = 1 ifTrue: [ ^ (aSpans endsOf: body from: start) bitOr: 1 << start ].
	^ self halves endsFrom: start in: aSpans
]

{ #category : 'private' }
XSRepeatTerm >> halves [
	"Answer an equal term as a sequence of two terms with half of my count. I count exactly min times, or from 0 to max, or at least once."

	| half |
	max ifNil: [ ^ body then: (body from: 0 to: nil) ].
	half := max // 2.
	^ (body from: (min min: half) to: half) then: (body from: (min min: max - half) to: max - half)
]

{ #category : 'comparing' }
XSRepeatTerm >> hasSamePartsAs: aTerm [

	^ min = aTerm min and: [ max = aTerm max and: [ body = aTerm body ] ]
]

{ #category : 'enumerating' }
XSRepeatTerm >> leavesDo: aBlock [

	body leavesDo: aBlock
]

{ #category : 'enumerating' }
XSRepeatTerm >> linearFormThen: aTerm do: aBlock [

	| next |
	next := body from: (min - 1 max: 0) to: (max ifNotNil: [ max - 1 ]).
	body linearFormThen: (next then: aTerm) do: aBlock
]

{ #category : 'accessing' }
XSRepeatTerm >> max [

	^ max
]

{ #category : 'accessing' }
XSRepeatTerm >> min [

	^ min
]

{ #category : 'printing' }
XSRepeatTerm >> printOn: aStream [

	aStream
		print: body;
		nextPut: ${;
		print: min;
		nextPut: $,.
	max ifNotNil: [ aStream print: max ].
	aStream nextPut: $}
]

{ #category : 'private' }
XSRepeatTerm >> repeatedFrom: least to: most [

	^ body from: least * min to: (max isNil | most isNil ifFalse: [ most * max ])
]

{ #category : 'initialization' }
XSRepeatTerm >> setBody: aTerm min: anInteger max: anIntegerOrNil [

	body := aTerm.
	min := anInteger.
	max := anIntegerOrNil.
	nullable := min = 0 or: [ body isNullable ].
	hash := ((body hash hashMultiply bitXor: min hash) hashMultiply bitXor: max hash) hashMultiply
]

{ #category : 'testing' }
XSRepeatTerm >> subsumes: aTerm [

	self == aTerm ifTrue: [ ^ true ].
	self class = aTerm class ifFalse: [ ^ false ].
	(min <= aTerm min and: [ body = aTerm body ]) ifFalse: [ ^ false ].
	^ max isNil or: [ aTerm max isNotNil and: [ aTerm max <= max ] ]
]
