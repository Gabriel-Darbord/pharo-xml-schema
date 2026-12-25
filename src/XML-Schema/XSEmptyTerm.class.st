"
I am the term that accepts the empty sequence and nothing else.

	XSEmptyTerm instance isNullable. ""true""
"
Class {
	#name : 'XSEmptyTerm',
	#superclass : 'XSTerm',
	#classInstVars : [
		'instance'
	],
	#category : 'XML-Schema-Automata',
	#package : 'XML-Schema',
	#tag : 'Automata'
}

{ #category : 'accessing' }
XSEmptyTerm class >> instance [

	^ instance ifNil: [ instance := self new ]
]

{ #category : 'matching' }
XSEmptyTerm >> endsFrom: start in: aSpans [

	^ 1 << start
]

{ #category : 'composing' }
XSEmptyTerm >> from: min to: max [

	^ self
]

{ #category : 'comparing' }
XSEmptyTerm >> hasSamePartsAs: aTerm [

	^ true
]

{ #category : 'initialization' }
XSEmptyTerm >> initialize [

	super initialize.
	nullable := true.
	hash := 1
]

{ #category : 'testing' }
XSEmptyTerm >> isEmptyTerm [

	^ true
]

{ #category : 'enumerating' }
XSEmptyTerm >> leavesDo: aBlock [
	"I have no leaf."

	
]

{ #category : 'enumerating' }
XSEmptyTerm >> linearFormThen: aTerm do: aBlock [
	"Nothing comes first in me."

	
]

{ #category : 'printing' }
XSEmptyTerm >> printOn: aStream [

	aStream nextPutAll: '()'
]

{ #category : 'composing' }
XSEmptyTerm >> then: aTerm [

	^ aTerm
]
