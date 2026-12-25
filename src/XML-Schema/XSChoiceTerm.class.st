"
I am the term that accepts what one of my alternatives accepts. Without alternatives I accept nothing at all, not even the empty sequence.

	XSChoiceTerm of: { XSLeafTerm on: 1. XSLeafTerm on: 2 }
"
Class {
	#name : 'XSChoiceTerm',
	#superclass : 'XSTerm',
	#instVars : [
		'alternatives'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'instance creation' }
XSChoiceTerm class >> of: aCollection [
	"Answer the term for the choice between the terms of aCollection."

	aCollection size = 1 ifTrue: [ ^ aCollection anyOne ].
	^ self new setAlternatives: aCollection asArray
]

{ #category : 'accessing' }
XSChoiceTerm >> alternatives [

	^ alternatives
]

{ #category : 'matching' }
XSChoiceTerm >> endsFrom: start in: aSpans [

	^ alternatives inject: 0 into: [ :ends :each | ends bitOr: (aSpans endsOf: each from: start) ]
]

{ #category : 'comparing' }
XSChoiceTerm >> hasSamePartsAs: aTerm [

	^ alternatives = aTerm alternatives
]

{ #category : 'enumerating' }
XSChoiceTerm >> leavesDo: aBlock [

	alternatives do: [ :each | each leavesDo: aBlock ]
]

{ #category : 'enumerating' }
XSChoiceTerm >> linearFormThen: aTerm do: aBlock [

	alternatives do: [ :each | each linearFormThen: aTerm do: aBlock ]
]

{ #category : 'printing' }
XSChoiceTerm >> printOn: aStream [

	aStream nextPut: $(.
	alternatives do: [ :each | aStream print: each ] separatedBy: [ aStream nextPutAll: ' | ' ].
	aStream nextPut: $)
]

{ #category : 'initialization' }
XSChoiceTerm >> setAlternatives: anArray [

	alternatives := anArray.
	nullable := anArray anySatisfy: [ :each | each isNullable ].
	hash := anArray inject: 3 into: [ :sum :each | (sum bitXor: each hash) hashMultiply ]
]
