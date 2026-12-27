"
I check the content of the group all in version 1.1, where an element can come more than once and where wildcards are allowed.

	XSContentModel11 for: type particle open: nil.
"
Class {
	#name : 'XSAllModel11',
	#superclass : 'XSAllModel',
	#instVars : [
		'wildcards'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'testing' }
XSAllModel11 >> hasRoomAt: anInteger with: anArray [
	"Answer whether the particle with this number can come once more."

	| max |
	max := (particles at: anInteger) max.
	^ max isNil or: [ (anArray at: anInteger) < max ]
]

{ #category : 'accessing' }
XSAllModel11 >> indexOf: anXSName with: anArray [
	"Answer the number of the particle for an element with this name, or 0. anArray says how often each particle came. An element declaration comes before a wildcard."

	| index |
	index := self indexOf: anXSName.
	(index > 0 and: [ self hasRoomAt: index with: anArray ]) ifTrue: [ ^ index ].
	^ wildcards
		  detect: [ :each | (self hasRoomAt: each with: anArray) and: [ (particles at: each) term allows: anXSName ] ]
		  ifNone: [ 0 ]
]

{ #category : 'testing' }
XSAllModel11 >> isCompleteWith: anArray [

	(isOptional and: [ anArray allSatisfy: [ :each | each = 0 ] ]) ifTrue: [ ^ true ].
	particles with: anArray do: [ :each :count | count < each min ifTrue: [ ^ false ] ].
	^ true
]

{ #category : 'initialization' }
XSAllModel11 >> setParticle: aParticle [

	isOptional := aParticle min = 0.
	particles := aParticle term particles.
	indices := Dictionary new.
	wildcards := OrderedCollection new.
	particles withIndexDo: [ :each :index |
			each kind = 'any'
				ifTrue: [ wildcards add: index ]
				ifFalse: [ each term declarations do: [ :declaration | indices at: declaration name put: index ] ] ]
]

{ #category : 'accessing' }
XSAllModel11 >> start [

	^ XSAllState11 model: self counts: (Array new: particles size withAll: 0)
]
