"
I am the term that accepts one occurrence of my symbol.

Two leaves are equal only when they are the same object: the rule ""Unique Particle Attribution"" speaks about places of a content model, and two places can hold the same symbol.

	XSLeafTerm on: (XSCharacterSet withAll: 'ab')
"
Class {
	#name : 'XSLeafTerm',
	#superclass : 'XSTerm',
	#instVars : [
		'symbol'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'instance creation' }
XSLeafTerm class >> on: anObject [

	^ self new symbol: anObject
]

{ #category : 'comparing' }
XSLeafTerm >> = anObject [

	^ self == anObject
]

{ #category : 'matching' }
XSLeafTerm >> endsFrom: start in: aSpans [

	^ (aSpans codeAfter: start) ifNil: [ 0 ] ifNotNil: [ :code |
			  (symbol includesCode: code)
				  ifTrue: [ 1 << (start + 1) ]
				  ifFalse: [ 0 ] ]
]

{ #category : 'initialization' }
XSLeafTerm >> initialize [

	super initialize.
	nullable := false.
	hash := self identityHash
]

{ #category : 'enumerating' }
XSLeafTerm >> leavesDo: aBlock [

	aBlock value: self
]

{ #category : 'enumerating' }
XSLeafTerm >> linearFormThen: aTerm do: aBlock [

	aBlock value: self value: aTerm
]

{ #category : 'printing' }
XSLeafTerm >> printOn: aStream [

	aStream print: symbol
]

{ #category : 'accessing' }
XSLeafTerm >> symbol [

	^ symbol
]

{ #category : 'accessing' }
XSLeafTerm >> symbol: anObject [

	symbol := anObject
]
