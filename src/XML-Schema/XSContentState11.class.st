"
I am a state of an XSContentModel11.

	(model start stepFor: (XSName localName: 'item')) state.
"
Class {
	#name : 'XSContentState11',
	#superclass : 'XSContentState',
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'private' }
XSContentState11 >> particleFor: anXSName [

	| wildcard |
	self next do: [ :each |
			(each key term allows: anXSName) ifTrue: [
					each key kind = 'element' ifTrue: [ ^ each key ].
					wildcard := each key ] ].
	^ wildcard
]
