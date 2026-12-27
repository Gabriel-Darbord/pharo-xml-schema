"
I am a state of an XSAllModel11. I know how often each of its particles came.

	(model start stepFor: (XSName localName: 'item')) state isComplete.
"
Class {
	#name : 'XSAllState11',
	#superclass : 'Object',
	#instVars : [
		'model',
		'counts'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'instance creation' }
XSAllState11 class >> model: aModel counts: anArray [

	^ self new setModel: aModel counts: anArray
]

{ #category : 'private' }
XSAllState11 >> countsWith: anInteger [
	"Answer the counts after one more element for this particle. Without an upper limit no more is counted than the lower one asks for."

	| particle count |
	particle := model particles at: anInteger.
	count := (counts at: anInteger) + 1.
	particle max ifNil: [ count := count min: (particle min max: 1) ].
	^ counts copy
		  at: anInteger put: count;
		  yourself
]

{ #category : 'accessing' }
XSAllState11 >> expected [
	"The particles that can still come."

	| result |
	result := OrderedCollection new.
	model particles withIndexDo: [ :each :index | (model hasRoomAt: index with: counts) ifTrue: [ result add: each ] ].
	^ result
]

{ #category : 'testing' }
XSAllState11 >> isComplete [

	^ model isCompleteWith: counts
]

{ #category : 'accessing' }
XSAllState11 >> key [

	^ counts
]

{ #category : 'private' }
XSAllState11 >> setModel: aModel counts: anArray [

	model := aModel.
	counts := anArray
]

{ #category : 'accessing' }
XSAllState11 >> stepFor: anXSName [

	| index |
	index := model indexOf: anXSName with: counts.
	index = 0 ifTrue: [ ^ nil ].
	^ XSContentStep new
		  particle: (model particles at: index);
		  state: (self class model: model counts: (self countsWith: index));
		  yourself
]

{ #category : 'accessing' }
XSAllState11 >> stepOverMissingFor: anXSName [
	"The elements of all have no order. So no element is missing before another one."

	^ nil
]
