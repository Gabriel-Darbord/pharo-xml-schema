"
I compare one value with one other value: eq ne lt le gt ge. When one of the two is missing, so is my own value.
"
Class {
	#name : 'XSValueComparisonNode',
	#superclass : 'XSComparisonNode',
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSValueComparisonNode class >> left: aNode operator: aString right: anotherNode [
	"Keep the sign that means the same."

	^ super
		  left: aNode
		  operator: (#( '=' '!=' '<' '<=' '>' '>=' ) at: (#( 'eq' 'ne' 'lt' 'le' 'gt' 'ge' ) indexOf: aString))
		  right: anotherNode
]

{ #category : 'evaluating' }
XSValueComparisonNode >> evaluateIn: aFocus [

	| first second |
	first := left atomIn: aFocus.
	second := right atomIn: aFocus.
	(first isNil or: [ second isNil ]) ifTrue: [ ^ #(  ) ].
	^ { (XSSimpleValue boolean: (self holdsFor: (self stringFrom: first) and: (self stringFrom: second))) }
]

{ #category : 'testing' }
XSValueComparisonNode >> isInAlternativeProfile [

	^ false
]

{ #category : 'evaluating' }
XSValueComparisonNode >> isTrueIn: aFocus [

	^ (self itemsIn: aFocus) in: [ :items | items isNotEmpty and: [ items first value ] ]
]

{ #category : 'evaluating' }
XSValueComparisonNode >> stringFrom: anAtom [
	"A value without a type is a string here."

	^ anAtom isUntyped
		  ifTrue: [ XSSimpleValue string: anAtom value ]
		  ifFalse: [ anAtom ]
]
