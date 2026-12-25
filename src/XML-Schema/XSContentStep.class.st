"
I say which particle an element belongs to, and the state of the content after it.
"
Class {
	#name : 'XSContentStep',
	#superclass : 'Object',
	#instVars : [
		'particle',
		'state'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSContentStep >> particle [

	^ particle
]

{ #category : 'accessing' }
XSContentStep >> particle: anObject [

	particle := anObject
]

{ #category : 'accessing' }
XSContentStep >> state [

	^ state
]

{ #category : 'accessing' }
XSContentStep >> state: anObject [

	state := anObject
]
