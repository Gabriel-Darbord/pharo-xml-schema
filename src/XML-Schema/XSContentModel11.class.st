"
I am the automaton of a content model in version 1.1. An element declaration counts before a wildcard that allows the same name.

	XSContentModel11 for: type particle open: type openContent.
"
Class {
	#name : 'XSContentModel11',
	#superclass : 'XSContentModel',
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSContentModel11 class >> for: aParticle open: anOpenContent [
	"Answer the model for a content. anOpenContent can be nil."

	| model |
	model := aParticle kind = 'all'
		         ifTrue: [ XSAllModel11 new setParticle: aParticle ]
		         ifFalse: [ self new setParticle: aParticle ].
	^ anOpenContent ifNil: [ model ] ifNotNil: [ XSOpenModel new setModel: model openContent: anOpenContent ]
]

{ #category : 'private' }
XSContentModel11 >> stateClass [

	^ XSContentState11
]
