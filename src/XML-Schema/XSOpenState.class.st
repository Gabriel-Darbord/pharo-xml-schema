"
I am a state of an XSOpenModel: the state of the inner model, and whether only elements of the open content can follow.

	model start isComplete.
"
Class {
	#name : 'XSOpenState',
	#superclass : 'Object',
	#instVars : [
		'model',
		'state',
		'isTail'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSOpenState class >> model: aModel state: aState isTail: aBoolean [

	^ self new setModel: aModel state: aState isTail: aBoolean
]

{ #category : 'private' }
XSOpenState >> after: aStep [
	"Answer a step of the inner model as one of mine."

	^ XSContentStep new
		  particle: aStep particle;
		  state: (self class model: model state: aStep state isTail: false);
		  yourself
]

{ #category : 'accessing' }
XSOpenState >> expected [

	| result |
	result := OrderedCollection new.
	isTail ifFalse: [ result addAll: state expected ].
	self isOpen ifTrue: [ result add: model particle ].
	^ result
]

{ #category : 'testing' }
XSOpenState >> isComplete [

	^ state isComplete
]

{ #category : 'testing' }
XSOpenState >> isOpen [
	"Answer whether an element of the open content can stand here. In the mode suffix the content before it has to be complete."

	^ isTail or: [ model isSuffix not or: [ state isComplete ] ]
]

{ #category : 'accessing' }
XSOpenState >> key [

	^ {
		  state key.
		  isTail }
]

{ #category : 'private' }
XSOpenState >> setModel: aModel state: aState isTail: aBoolean [

	model := aModel.
	state := aState.
	isTail := aBoolean
]

{ #category : 'accessing' }
XSOpenState >> stepFor: anXSName [

	isTail ifFalse: [ (state stepFor: anXSName) ifNotNil: [ :step | ^ self after: step ] ].
	(self isOpen and: [ model particle term allows: anXSName ]) ifFalse: [ ^ nil ].
	^ XSContentStep new
		  particle: model particle;
		  state: (self class model: model state: state isTail: model isSuffix);
		  yourself
]

{ #category : 'accessing' }
XSOpenState >> stepOverMissingFor: anXSName [

	isTail ifTrue: [ ^ nil ].
	^ (state stepOverMissingFor: anXSName) ifNotNil: [ :step | self after: step ]
]
