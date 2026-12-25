"
I am the content of a complex type with the group all. Its elements come in any order, each one at most once.

An automaton for all orders would be huge. My states, see XSAllState, only know which elements came already.
"
Class {
	#name : 'XSAllModel',
	#superclass : 'Object',
	#instVars : [
		'particles',
		'indices',
		'required',
		'isOptional'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSAllModel >> indexOf: anXSName [
	"Answer the number of the particle for an element with this name, or 0."

	^ indices at: anXSName ifAbsent: [ 0 ]
]

{ #category : 'testing' }
XSAllModel >> isCompleteWith: anInteger [
	"Answer whether the content may end when the particles in the bits of anInteger came."

	^ (anInteger bitAnd: required) = required or: [ isOptional and: [ anInteger = 0 ] ]
]

{ #category : 'accessing' }
XSAllModel >> particles [

	^ particles
]

{ #category : 'initialization' }
XSAllModel >> setParticle: aParticle [

	isOptional := aParticle min = 0.
	particles := aParticle term particles reject: [ :each | each max = 0 ].
	required := 0.
	indices := Dictionary new.
	particles withIndexDo: [ :each :index |
			each min > 0 ifTrue: [ required := required bitAt: index put: 1 ].
			each term declarations do: [ :declaration | indices at: declaration name put: index ] ]
]

{ #category : 'accessing' }
XSAllModel >> start [
	"The state before the first element."

	^ XSAllState new setModel: self seen: 0
]
