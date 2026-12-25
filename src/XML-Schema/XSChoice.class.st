"
I am the model group of which one particle is taken. Without particles nothing is valid, not even an empty content.
"
Class {
	#name : 'XSChoice',
	#superclass : 'XSModelGroup',
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSChoice >> kind [

	^ 'choice'
]

{ #category : 'converting' }
XSChoice >> termFor: aParticle withSmallCounts: aBoolean [

	^ XSChoiceTerm of: (particles collect: [ :each | each asTermWithSmallCounts: aBoolean ])
]

{ #category : 'accessing' }
XSChoice >> totalMax [

	| most |
	most := 0.
	particles do: [ :each | most := most max: (each totalMax ifNil: [ ^ nil ]) ].
	^ most
]

{ #category : 'accessing' }
XSChoice >> totalMin [

	^ particles
		  ifEmpty: [ 0 ]
		  ifNotEmpty: [ particles inject: particles first totalMin into: [ :least :each | least min: each totalMin ] ]
]
