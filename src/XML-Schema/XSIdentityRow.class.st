"
I am the row of an XSIdentityTable for one element that the selector finds. My values are those of the fields.

I am broken when a field has an invalid value. This is an error already, and gives no second one here.
"
Class {
	#name : 'XSIdentityRow',
	#superclass : 'Object',
	#instVars : [
		'table',
		'element',
		'depth',
		'values',
		'nodes',
		'isBroken'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'reading' }
XSIdentityRow >> beBroken [

	isBroken := true
]

{ #category : 'reading' }
XSIdentityRow >> breakFor: anInteger because: aString [

	isBroken ifTrue: [ ^ self ].
	isBroken := true.
	element problem: 'cvc-identity-constraint.3' reason: ('The field {1} of {2} {3}' format: {
				 (table constraint fields at: anInteger) expression.
				 table constraint name localName.
				 aString })
]

{ #category : 'accessing' }
XSIdentityRow >> element [

	^ element
]

{ #category : 'reading' }
XSIdentityRow >> enter: anAssessment names: aCollection [
	"An element begins in my element, or is it. aCollection has the names on the way to it."

	table constraint fields withIndexDo: [ :field :index |
			field branches do: [ :branch |
					(branch matches: aCollection after: depth) ifTrue: [
							branch attribute
								ifNil: [ self meet: anAssessment at: index ]
								ifNotNil: [ :test | self takeAttributesOf: anAssessment for: test at: index ] ] ] ]
]

{ #category : 'testing' }
XSIdentityRow >> isBroken [

	^ isBroken
]

{ #category : 'testing' }
XSIdentityRow >> isWithoutGaps [
	"Answer whether each field has a value."

	^ values noneSatisfy: [ :each | each isNil ]
]

{ #category : 'accessing' }
XSIdentityRow >> keySequence [
	"My values as one object that has a hash. Most constraints have one field."

	^ values size = 1
		  ifTrue: [ values first ]
		  ifFalse: [ values ]
]

{ #category : 'accessing' }
XSIdentityRow >> label [
	"My values for a message to people."

	^ ', ' join: (values collect: [ :each | each lexical ])
]

{ #category : 'reading' }
XSIdentityRow >> leave: anAssessment [
	"An element ends. Its value is known now."

	nodes withIndexDo: [ :each :index | each == anAssessment ifTrue: [ self takeElement: anAssessment at: index ] ]
]

{ #category : 'reading' }
XSIdentityRow >> meet: aNode at: anInteger [
	"A field leads to aNode. Answer whether it is the first one."

	| known |
	known := nodes at: anInteger.
	known == aNode ifTrue: [ ^ false ].
	known ifNil: [
			nodes at: anInteger put: aNode.
			^ true ].
	self breakFor: anInteger because: 'finds more than one node'.
	^ false
]

{ #category : 'accessing' }
XSIdentityRow >> missingFields [
	"The fields without a value, for a message to people."

	| result |
	result := OrderedCollection new.
	values with: table constraint fields do: [ :value :field | value ifNil: [ result add: field expression ] ].
	^ ', ' join: result
]

{ #category : 'initialization' }
XSIdentityRow >> setTable: aTable element: anAssessment depth: anInteger [

	table := aTable.
	element := anAssessment.
	depth := anInteger.
	values := Array new: aTable constraint fields size.
	nodes := Array new: values size.
	isBroken := false
]

{ #category : 'reading' }
XSIdentityRow >> take: anAssessment at: anInteger [
	"The node has a wrong or an open value when it has none here. This was reported already."

	anAssessment value
		ifNil: [ (anAssessment declaration isNotNil or: [ anAssessment openRule isNotNil ]) ifTrue: [ self beBroken ] ]
		ifNotNil: [ :value | values at: anInteger put: (element version fieldValueOf: value) ]
]

{ #category : 'reading' }
XSIdentityRow >> takeAttributesOf: anAssessment for: aNameTest at: anInteger [

	anAssessment attributes do: [ :each |
		((aNameTest matches: each name) and: [ self meet: each at: anInteger ]) ifTrue: [ self take: each at: anInteger ] ]
]

{ #category : 'reading' }
XSIdentityRow >> takeElement: anAssessment at: anInteger [

	anAssessment hasSimpleContent ifFalse: [ ^ self breakFor: anInteger because: 'finds an element that has no simple type' ].
	(table constraint isKey and: [ anAssessment isNillable ]) ifTrue: [
			isBroken := true.
			^ anAssessment
				  problem: 'cvc-identity-constraint.4.2.3'
				  reason: ('The element is a field of the key {1}, so it must not be nillable' format: { table constraint name localName }) ].
	anAssessment isNilled ifFalse: [ self take: anAssessment at: anInteger ]
]
