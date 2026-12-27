"
I am a state of a content whose particles can overlap. An element leads to all the places that its name can lead to. So I find out what a content allows, and not which particle an element belongs to.

The checks of a schema use me for a content that is only put together for a comparison, see XSMergedModel.
"
Class {
	#name : 'XSMergedState',
	#superclass : 'XSContentState11',
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'private' }
XSMergedState >> findStepFor: anXSName [
	"Follow all particles that allow the name. The first one speaks for all."

	| particles rest |
	particles := self expected select: [ :each | each term allows: anXSName ].
	particles ifEmpty: [ ^ nil ].
	rest := Set new.
	self next do: [ :each | (particles includes: each key) ifTrue: [ rest add: each value ] ].
	^ XSContentStep new
		  particle: (particles detect: [ :each | each kind = 'element' ] ifNone: [ particles first ]);
		  state: (model stateFor: (self withoutSubsumed: rest));
		  yourself
]
