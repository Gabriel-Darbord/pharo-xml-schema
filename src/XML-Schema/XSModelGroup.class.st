"
I am a group of particles in a content model. My subclasses are the three compositors sequence, choice and all.
"
Class {
	#name : 'XSModelGroup',
	#superclass : 'Object',
	#instVars : [
		'particles'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSModelGroup class >> of: aCollection [

	^ self new
		  particles: aCollection;
		  yourself
]

{ #category : 'initialization' }
XSModelGroup >> initialize [

	super initialize.
	particles := #(  )
]

{ #category : 'testing' }
XSModelGroup >> isModelGroup [

	^ true
]

{ #category : 'accessing' }
XSModelGroup >> kind [

	self subclassResponsibility
]

{ #category : 'enumerating' }
XSModelGroup >> leavesOf: aParticle do: aBlock [

	particles do: [ :each | each leavesDo: aBlock ]
]

{ #category : 'accessing' }
XSModelGroup >> particles [

	^ particles
]

{ #category : 'accessing' }
XSModelGroup >> particles: anObject [

	particles := anObject
]

{ #category : 'printing' }
XSModelGroup >> printOn: aStream [

	aStream
		<< self kind;
		<< '['.
	particles do: [ :each | aStream print: each term ] separatedBy: [ aStream space ].
	aStream nextPut: $]
]

{ #category : 'converting' }
XSModelGroup >> termFor: aParticle withSmallCounts: aBoolean [

	self subclassResponsibility
]

{ #category : 'accessing' }
XSModelGroup >> totalMax [

	| sum |
	sum := 0.
	particles do: [ :each | sum := sum + (each totalMax ifNil: [ ^ nil ]) ].
	^ sum
]

{ #category : 'accessing' }
XSModelGroup >> totalMin [

	^ particles inject: 0 into: [ :sum :each | sum + each totalMin ]
]
