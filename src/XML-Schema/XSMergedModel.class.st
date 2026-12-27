"
I am a content model whose particles can overlap, see XSMergedState. No document is validated with me.
"
Class {
	#name : 'XSMergedModel',
	#superclass : 'XSContentModel11',
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'private' }
XSMergedModel >> stateClass [

	^ XSMergedState
]
