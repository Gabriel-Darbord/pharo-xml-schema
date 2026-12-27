"
I check the constraints key, unique and keyref of one element of a document, while the elements in it go by. I know the names on the way from my element to the current one.
"
Class {
	#name : 'XSIdentityScope',
	#superclass : 'Object',
	#instVars : [
		'element',
		'names',
		'tables'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSIdentityScope >> element [

	^ element
]

{ #category : 'ending' }
XSIdentityScope >> end: aValidator [
	"All of my element is read."

	tables do: [ :each |
			(each constraint isKeyref not and: [ aValidator needsKeysOf: each constraint ]) ifTrue: [
				element addOwnKeys: each keys for: each constraint ] ].
	tables do: [ :each | each constraint isKeyref ifTrue: [ each resolveIn: element ] ]
]

{ #category : 'reading' }
XSIdentityScope >> enter: anAssessment [
	"An element begins: my own one or one in it."

	anAssessment == element ifFalse: [ names addLast: anAssessment name ].
	tables do: [ :each |
			anAssessment isSkipped
				ifTrue: [ each skip: anAssessment ]
				ifFalse: [ each enter: anAssessment names: names ] ]
]

{ #category : 'reading' }
XSIdentityScope >> leave: anAssessment [

	anAssessment isSkipped ifFalse: [ tables do: [ :each | each leave: anAssessment ] ].
	anAssessment == element ifFalse: [ names removeLast ]
]

{ #category : 'testing' }
XSIdentityScope >> needsKeysOf: aConstraint [
	"Answer whether a keyref of mine asks for the keys of aConstraint."

	^ tables anySatisfy: [ :each | each constraint isKeyref and: [ each constraint refer == aConstraint ] ]
]

{ #category : 'initialization' }
XSIdentityScope >> setElement: anAssessment constraints: aCollection [

	element := anAssessment.
	names := OrderedCollection new.
	tables := aCollection asArray collect: [ :each | XSIdentityTable new setConstraint: each ]
]
