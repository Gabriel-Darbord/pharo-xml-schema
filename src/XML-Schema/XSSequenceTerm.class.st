"
I am the term that accepts what my first part accepts, followed by what my rest accepts.

I am made with XSTerm>>then:, which leaves out empty parts.

	(XSLeafTerm on: 1) then: (XSLeafTerm on: 2)
"
Class {
	#name : 'XSSequenceTerm',
	#superclass : 'XSTerm',
	#instVars : [
		'first',
		'rest'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'instance creation' }
XSSequenceTerm class >> first: aTerm rest: anotherTerm [

	^ self new setFirst: aTerm rest: anotherTerm
]

{ #category : 'matching' }
XSSequenceTerm >> endsFrom: start in: aSpans [

	| ends |
	ends := 0.
	aSpans positionsIn: (aSpans endsOf: first from: start) do: [ :middle | ends := ends bitOr: (aSpans endsOf: rest from: middle) ].
	^ ends
]

{ #category : 'accessing' }
XSSequenceTerm >> first [

	^ first
]

{ #category : 'comparing' }
XSSequenceTerm >> hasSamePartsAs: aTerm [

	^ first = aTerm first and: [ rest = aTerm rest ]
]

{ #category : 'enumerating' }
XSSequenceTerm >> leavesDo: aBlock [

	first leavesDo: aBlock.
	rest leavesDo: aBlock
]

{ #category : 'enumerating' }
XSSequenceTerm >> linearFormThen: aTerm do: aBlock [

	first linearFormThen: (rest then: aTerm) do: aBlock.
	first isNullable ifTrue: [ rest linearFormThen: aTerm do: aBlock ]
]

{ #category : 'printing' }
XSSequenceTerm >> printOn: aStream [

	aStream
		print: first;
		nextPutAll: ', ';
		print: rest
]

{ #category : 'accessing' }
XSSequenceTerm >> rest [

	^ rest
]

{ #category : 'initialization' }
XSSequenceTerm >> setFirst: aTerm rest: anotherTerm [

	first := aTerm.
	rest := anotherTerm.
	nullable := first isNullable and: [ rest isNullable ].
	hash := (first hash hashMultiply bitXor: rest hash) hashMultiply
]

{ #category : 'testing' }
XSSequenceTerm >> subsumes: aTerm [

	self == aTerm ifTrue: [ ^ true ].
	^ self class = aTerm class and: [ (first subsumes: aTerm first) and: [ rest subsumes: aTerm rest ] ]
]
