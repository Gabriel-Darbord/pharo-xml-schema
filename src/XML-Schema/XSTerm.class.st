"
I am an expression over symbols: the common form of a regular expression, whose symbols are sets of characters, and of a content model, whose symbols are particles.

I answer my linear form: each symbol that can come first, with the term for what may follow it. An automaton is built from these answers one state at a time, as the input asks for them. Its states are sets of terms, and there are never more terms in a state than the expression has symbols, times the values of its counters.

A count stays a number: a{0,1000000} is one term, not a million of them.

I compare by structure, and I keep my hash, because the states of an automaton are found by their terms.
"
Class {
	#name : 'XSTerm',
	#superclass : 'Object',
	#instVars : [
		'nullable',
		'hash'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'comparing' }
XSTerm >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ hash = anObject hash and: [ self hasSamePartsAs: anObject ] ]
]

{ #category : 'private' }
XSTerm >> canRepeatFrom: min to: max [
	"Answer whether repetitions of me can be folded into my own count."

	^ false
]

{ #category : 'matching' }
XSTerm >> endsFrom: start in: aSpans [
	"Answer the positions where I can end when I begin at start, as an integer with one bit for each."

	self subclassResponsibility
]

{ #category : 'composing' }
XSTerm >> from: min to: max [
	"Answer the term for min to max repetitions of me. A max of nil means without limit."

	| least |
	max = 0 ifTrue: [ ^ XSEmptyTerm instance ].
	(min = 1 and: [ max = 1 ]) ifTrue: [ ^ self ].
	least := nullable
		         ifTrue: [ 0 ]
		         ifFalse: [ min ].
	^ (self canRepeatFrom: least to: max)
		  ifTrue: [ self repeatedFrom: least to: max ]
		  ifFalse: [ XSRepeatTerm body: self min: least max: max ]
]

{ #category : 'comparing' }
XSTerm >> hasSamePartsAs: aTerm [
	"Answer whether I equal a term of my own class."

	^ self == aTerm
]

{ #category : 'comparing' }
XSTerm >> hash [

	^ hash
]

{ #category : 'testing' }
XSTerm >> isEmptyTerm [

	^ false
]

{ #category : 'testing' }
XSTerm >> isNullable [
	"Answer whether I accept the empty sequence."

	^ nullable
]

{ #category : 'enumerating' }
XSTerm >> leavesDo: aBlock [

	self subclassResponsibility
]

{ #category : 'enumerating' }
XSTerm >> linearForm [
	"Answer my linear form as associations from a leaf to the term that follows it."

	^ OrderedCollection streamContents: [ :stream | self linearFormDo: [ :leaf :next | stream nextPut: leaf -> next ] ]
]

{ #category : 'enumerating' }
XSTerm >> linearFormDo: aBlock [
	"Evaluate aBlock with each leaf that can come first and the term for what can follow it."

	self linearFormThen: XSEmptyTerm instance do: aBlock
]

{ #category : 'enumerating' }
XSTerm >> linearFormThen: aTerm do: aBlock [
	"Evaluate aBlock with each leaf that can come first in me, and the term for what can follow it in me and then in aTerm."

	self subclassResponsibility
]

{ #category : 'composing' }
XSTerm >> or: aTerm [
	"Answer the term for what I accept or aTerm accepts."

	^ XSChoiceTerm of: {
			  self.
			  aTerm }
]

{ #category : 'private' }
XSTerm >> repeatedFrom: min to: max [
	"Answer the repetition of myself with counts folded into mine. Only a term that answers true to canRepeatFrom:to: gets this message."

	^ XSRepeatTerm body: self min: min max: max
]

{ #category : 'testing' }
XSTerm >> subsumes: aTerm [
	"Answer whether I am seen to accept all that aTerm accepts. The answer false says nothing."

	^ self = aTerm
]

{ #category : 'composing' }
XSTerm >> then: aTerm [
	"Answer the term for what I accept, followed by what aTerm accepts."

	aTerm isEmptyTerm ifTrue: [ ^ self ].
	^ XSSequenceTerm first: self rest: aTerm
]
