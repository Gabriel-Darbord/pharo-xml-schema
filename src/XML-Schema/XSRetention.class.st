"
I count what is kept of a document for the assertions that look into elements: one for each node, and one for each character of text. When this is more than my limit, nothing more is kept, and those assertions get no result.

I start again when the outermost element with such an assertion ends. My peak tells how much was kept at one time.

XSRetention new addText: 'three'; peak
"
Class {
	#name : 'XSRetention',
	#superclass : 'Object',
	#instVars : [
		'size',
		'peak',
		'limit',
		'order',
		'isFull'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSRetention class >> defaultLimit [

	^ 10000000
]

{ #category : 'adding' }
XSRetention >> add: anInteger [
	"Answer the place of a new node in the document, or nil when there is no room for it."

	isFull ifTrue: [ ^ nil ].
	size + anInteger > limit ifTrue: [
			isFull := true.
			^ nil ].
	size := size + anInteger.
	peak := peak max: size.
	order := order + 1.
	^ order
]

{ #category : 'adding' }
XSRetention >> addNode [

	^ self add: 1
]

{ #category : 'adding' }
XSRetention >> addText: aString [

	^ self addTextOfSize: aString size
]

{ #category : 'adding' }
XSRetention >> addTextOfSize: anInteger [

	^ self add: 1 + anInteger
]

{ #category : 'adding' }
XSRetention >> end [
	"Nothing is kept any more."

	size := 0.
	order := 0.
	isFull := false
]

{ #category : 'initialization' }
XSRetention >> initialize [

	super initialize.
	limit := self class defaultLimit.
	peak := 0.
	self end
]

{ #category : 'testing' }
XSRetention >> isFull [

	^ isFull
]

{ #category : 'accessing' }
XSRetention >> lastOrder [

	^ order
]

{ #category : 'accessing' }
XSRetention >> limit [

	^ limit
]

{ #category : 'accessing' }
XSRetention >> limit: anInteger [

	limit := anInteger
]

{ #category : 'accessing' }
XSRetention >> peak [
	"The greatest number of nodes and characters that were kept at one time."

	^ peak
]

{ #category : 'accessing' }
XSRetention >> size [

	^ size
]
