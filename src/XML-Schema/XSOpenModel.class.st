"
I add an open content to another model of a content. I take an element with the wildcard of the open content only when the other model has no place for it.

	XSContentModel11 for: type particle open: type openContent.
"
Class {
	#name : 'XSOpenModel',
	#superclass : 'Object',
	#instVars : [
		'model',
		'particle',
		'isSuffix'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'testing' }
XSOpenModel >> isSuffix [

	^ isSuffix
]

{ #category : 'accessing' }
XSOpenModel >> particle [
	"The particle for the elements of the open content."

	^ particle
]

{ #category : 'private' }
XSOpenModel >> setModel: aModel openContent: anOpenContent [

	model := aModel.
	isSuffix := anOpenContent isSuffix.
	particle := XSParticle on: anOpenContent wildcard from: 0 to: nil
]

{ #category : 'accessing' }
XSOpenModel >> start [

	^ XSOpenState model: self state: model start isTail: false
]
