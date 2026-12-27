"
I am the automaton of the content of a complex type. My states are made when a document needs them, from the particle of the type.

A state is a set of terms, see XSTerm, and an element leads to the terms that can follow it. A count in the schema is a number in a term and not a copy of it. So a large maxOccurs costs nothing before a document uses it, and I keep only a limited number of states.

	(XSContentModel for: aType particle) start stepFor: (XSName localName: 'item')
"
Class {
	#name : 'XSContentModel',
	#superclass : 'Object',
	#instVars : [
		'start',
		'states',
		'mutex'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSContentModel class >> for: aParticle [
	"Answer the model for the content that aParticle describes."

	^ aParticle kind = 'all'
		  ifTrue: [ XSAllModel new setParticle: aParticle ]
		  ifFalse: [ self new setParticle: aParticle ]
]

{ #category : 'initialization' }
XSContentModel >> initialize [

	super initialize.
	states := Dictionary new.
	mutex := Semaphore forMutualExclusion
]

{ #category : 'initialization' }
XSContentModel >> setParticle: aParticle [

	start := self stateFor: (Set with: aParticle asTerm)
]

{ #category : 'accessing' }
XSContentModel >> start [
	"The state before the first element."

	^ start
]

{ #category : 'private' }
XSContentModel >> stateClass [

	^ XSContentState
]

{ #category : 'accessing' }
XSContentModel >> stateFor: aSetOfTerms [
	"Answer the state for aSetOfTerms. It is kept when there is still room."

	^ mutex critical: [
			  states at: aSetOfTerms ifAbsent: [
					  | state |
					  state := self stateClass for: aSetOfTerms in: self.
					  states size < self stateLimit ifTrue: [
							  state beKept.
							  states at: aSetOfTerms put: state ].
					  state ] ]
]

{ #category : 'accessing' }
XSContentModel >> stateLimit [
	"The number of states that I keep. Later ones are made again each time."

	^ 2000
]
