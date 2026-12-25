"
I am the model group whose particles come one after the other.
"
Class {
	#name : 'XSSequence',
	#superclass : 'XSModelGroup',
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSSequence >> kind [

	^ 'sequence'
]

{ #category : 'converting' }
XSSequence >> termFor: aParticle withSmallCounts: aBoolean [

	^ particles reverse inject: XSEmptyTerm instance into: [ :rest :each | (each asTermWithSmallCounts: aBoolean) then: rest ]
]
