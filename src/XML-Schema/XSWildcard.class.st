"
I stand for elements or attributes that a schema does not name. My constraint says from which namespaces they come.

My processContents says how a matched item is checked: strict asks for its declaration, lax takes a declaration when there is one, and skip checks nothing.
"
Class {
	#name : 'XSWildcard',
	#superclass : 'Object',
	#instVars : [
		'constraint',
		'processContents'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'testing' }
XSWildcard >> allows: anXSName [

	^ constraint allowsName: anXSName
]

{ #category : 'accessing' }
XSWildcard >> constraint [

	^ constraint
]

{ #category : 'accessing' }
XSWildcard >> constraint: anObject [

	constraint := anObject
]

{ #category : 'validating' }
XSWildcard >> declare: anAssessment [
	"An element of a document stands where I am. The schema may have a declaration for it."

	self isSkip
		ifTrue: [ anAssessment beSkipped ]
		ifFalse: [ anAssessment beStrict: self isStrict ]
]

{ #category : 'initialization' }
XSWildcard >> initialize [

	super initialize.
	constraint := XSNamespaceConstraint any.
	processContents := 'strict'
]

{ #category : 'operations' }
XSWildcard >> intersectionWith: aWildcard [

	^ self copy
		  constraint: (constraint intersectionWith: aWildcard constraint);
		  yourself
]

{ #category : 'testing' }
XSWildcard >> isModelGroup [

	^ false
]

{ #category : 'testing' }
XSWildcard >> isSkip [

	^ processContents = 'skip'
]

{ #category : 'testing' }
XSWildcard >> isStrict [

	^ processContents = 'strict'
]

{ #category : 'accessing' }
XSWildcard >> kind [

	^ 'any'
]

{ #category : 'accessing' }
XSWildcard >> label [

	^ 'an element of ' , constraint label
]

{ #category : 'enumerating' }
XSWildcard >> leavesOf: aParticle do: aBlock [

	aBlock value: aParticle
]

{ #category : 'printing' }
XSWildcard >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << constraint label << ', ' << processContents << ')'
]

{ #category : 'accessing' }
XSWildcard >> processContents [

	^ processContents
]

{ #category : 'accessing' }
XSWildcard >> processContents: anObject [

	processContents := anObject
]

{ #category : 'accessing' }
XSWildcard >> strength [
	"The stricter my processContents, the greater the number."

	^ #( 'skip' 'lax' 'strict' ) indexOf: processContents
]

{ #category : 'converting' }
XSWildcard >> termFor: aParticle withSmallCounts: aBoolean [

	^ XSLeafTerm on: aParticle
]

{ #category : 'accessing' }
XSWildcard >> totalMax [

	^ 1
]

{ #category : 'accessing' }
XSWildcard >> totalMin [

	^ 1
]

{ #category : 'operations' }
XSWildcard >> unionWith: aWildcard [
	"Answer a wildcard for the namespaces of both of us, with my way to process."

	^ self copy
		  constraint: (constraint unionWith: aWildcard constraint);
		  yourself
]

{ #category : 'converting' }
XSWildcard >> withSiblings: aSet [
	"Answer a wildcard for a content model whose elements have the names of aSet."

	constraint isWithoutSiblings ifFalse: [ ^ self ].
	^ self copy
		  constraint: (constraint resolvedWithSiblings: aSet);
		  yourself
]
