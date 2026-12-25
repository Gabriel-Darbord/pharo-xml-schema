"
I say how often my term occurs in a content model. The term is an element declaration, a wildcard or a model group. A max of nil means unbounded.
"
Class {
	#name : 'XSParticle',
	#superclass : 'Object',
	#instVars : [
		'min',
		'max',
		'term'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'testing' }
XSParticle class >> isRange: min to: max within: aMin to: aMax [

	^ min >= aMin and: [ aMax isNil or: [ max isNotNil and: [ max <= aMax ] ] ]
]

{ #category : 'instance creation' }
XSParticle class >> on: aTerm [

	^ self new
		  term: aTerm;
		  yourself
]

{ #category : 'instance creation' }
XSParticle class >> on: aTerm from: min to: max [

	^ self new
		  term: aTerm;
		  min: min;
		  max: max;
		  yourself
]

{ #category : 'converting' }
XSParticle >> asTerm [
	"Answer my content model as a term, see XSTerm. The leaves hold particles of elements and wildcards."

	^ self asTermWithSmallCounts: false
]

{ #category : 'converting' }
XSParticle >> asTermWithSmallCounts: aBoolean [
	"With small counts the term does not accept the same any more, but the same leaves can follow each other. This is enough to look for ambiguity."

	| body |
	body := term termFor: self withSmallCounts: aBoolean.
	aBoolean ifFalse: [ ^ body from: min to: max ].
	max ifNil: [ ^ body from: (min min: 1) to: nil ].
	min = max ifTrue: [ ^ body from: (min min: 2) to: (max min: 2) ].
	^ body from: (min min: 1) to: (max min: 2)
]

{ #category : 'testing' }
XSParticle >> hasRangeWithin: aMin to: aMax [
	"The rule range-ok: answer whether my counts lie between aMin and aMax."

	^ self class
		  isRange: min
		  to: max
		  within: aMin
		  to: aMax
]

{ #category : 'initialization' }
XSParticle >> initialize [

	super initialize.
	min := 1.
	max := 1
]

{ #category : 'testing' }
XSParticle >> isEmptiable [

	^ self totalMin = 0
]

{ #category : 'testing' }
XSParticle >> isUnbounded [

	^ max isNil
]

{ #category : 'testing' }
XSParticle >> isWithoutMeaning [
	"Answer whether I am a group that allows nothing but emptiness. The standard calls it pointless."

	^ term isModelGroup and: [ term particles isEmpty and: [ self kind ~= 'choice' or: [ min = 0 ] ] ]
]

{ #category : 'accessing' }
XSParticle >> kind [
	"One of element, any, all, choice and sequence."

	^ term kind
]

{ #category : 'accessing' }
XSParticle >> label [
	"A name for messages to people."

	self kind = 'element' ifTrue: [ ^ 'the element ' , term name localName ].
	self kind = 'any' ifTrue: [ ^ 'a wildcard' ].
	^ String streamContents: [ :stream | stream << 'the ' << self kind << ' group' ]
]

{ #category : 'enumerating' }
XSParticle >> leavesDo: aBlock [
	"Evaluate aBlock with each particle of an element or a wildcard in me."

	term leavesOf: self do: aBlock
]

{ #category : 'accessing' }
XSParticle >> max [

	^ max
]

{ #category : 'accessing' }
XSParticle >> max: anObject [

	max := anObject
]

{ #category : 'accessing' }
XSParticle >> min [

	^ min
]

{ #category : 'accessing' }
XSParticle >> min: anObject [

	min := anObject
]

{ #category : 'testing' }
XSParticle >> occursOnce [

	^ min = 1 and: [ max = 1 ]
]

{ #category : 'printing' }
XSParticle >> printOn: aStream [

	super printOn: aStream.
	aStream
		<< '(';
		print: term;
		<< ' ';
		print: min;
		<< '..'.
	max ifNil: [ aStream nextPut: $* ] ifNotNil: [ aStream print: max ].
	aStream nextPut: $)
]

{ #category : 'accessing' }
XSParticle >> term [

	^ term
]

{ #category : 'accessing' }
XSParticle >> term: anObject [

	term := anObject
]

{ #category : 'accessing' }
XSParticle >> totalMax [
	"The greatest number of elements that I stand for, or nil when it is unbounded."

	max = 0 ifTrue: [ ^ 0 ].
	^ term totalMax ifNotNil: [ :total |
			  total = 0
				  ifTrue: [ 0 ]
				  ifFalse: [ max ifNotNil: [ max * total ] ] ]
]

{ #category : 'accessing' }
XSParticle >> totalMin [
	"The least number of elements that I stand for, my effective total range in the standard."

	^ min * term totalMin
]

{ #category : 'converting' }
XSParticle >> withTerm: aTerm [

	^ self copy
		  term: aTerm;
		  yourself
]
