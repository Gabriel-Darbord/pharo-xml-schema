"
I am a state of an XSAllModel. The bits of the number seen are the particles that an element belongs to already.
"
Class {
	#name : 'XSAllState',
	#superclass : 'Object',
	#instVars : [
		'model',
		'seen'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSAllState >> expected [
	"The particles that did not come yet."

	| result |
	result := OrderedCollection new.
	model particles withIndexDo: [ :each :index | (seen bitAt: index) = 0 ifTrue: [ result add: each ] ].
	^ result
]

{ #category : 'testing' }
XSAllState >> isComplete [
	"Answer whether the content may end here."

	^ model isCompleteWith: seen
]

{ #category : 'accessing' }
XSAllState >> key [

	^ seen
]

{ #category : 'initialization' }
XSAllState >> setModel: aModel seen: anInteger [

	model := aModel.
	seen := anInteger
]

{ #category : 'accessing' }
XSAllState >> stepFor: anXSName [
	"Answer the step for an element with this name, or nil when it may not stand here."

	| index |
	index := model indexOf: anXSName.
	(index = 0 or: [ (seen bitAt: index) = 1 ]) ifTrue: [ ^ nil ].
	^ XSContentStep new
		  particle: (model particles at: index);
		  state: (self class new setModel: model seen: (seen bitAt: index put: 1));
		  yourself
]

{ #category : 'recovering' }
XSAllState >> stepOverMissingFor: anXSName [
	"The elements of all have no order. So no element is missing before another one."

	^ nil
]
