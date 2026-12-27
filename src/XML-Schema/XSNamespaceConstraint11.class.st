"
I am the namespace constraint of a wildcard in version 1.1. I can also refuse single names, all names that the schema declares, and the names of the elements that a content model has.

	(XSNamespaceConstraint11 any disallowing: { XSName localName: 'note' }) allowsName: (XSName localName: 'note').
	""false""
"
Class {
	#name : 'XSNamespaceConstraint11',
	#superclass : 'XSNamespaceConstraint',
	#instVars : [
		'disallowedNames',
		'isWithoutDefined',
		'isWithoutSiblings',
		'definedNames',
		'siblingNames'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'comparing' }
XSNamespaceConstraint11 >> = anObject [

	^ super = anObject and: [
			  disallowedNames = anObject disallowedNames and: [
					  isWithoutDefined = anObject isWithoutDefined and: [
						  isWithoutSiblings = anObject isWithoutSiblings and: [ siblingNames = anObject siblingNames ] ] ] ]
]

{ #category : 'testing' }
XSNamespaceConstraint11 >> allowsName: anXSName [

	(self allows: anXSName namespace) ifFalse: [ ^ false ].
	(disallowedNames includes: anXSName) ifTrue: [ ^ false ].
	(isWithoutDefined and: [ definedNames includes: anXSName ]) ifTrue: [ ^ false ].
	^ (siblingNames includes: anXSName) not
]

{ #category : 'private' }
XSNamespaceConstraint11 >> allowsWritten: anXSName [
	"Answer whether I allow a name when only the names count that the schema writes."

	^ (self allows: anXSName namespace) and: [ (disallowedNames includes: anXSName) not ]
]

{ #category : 'private' }
XSNamespaceConstraint11 >> beWithoutSiblings [

	isWithoutSiblings := true
]

{ #category : 'accessing' }
XSNamespaceConstraint11 >> definedNames [
	"All names that a wildcard without them refuses."

	^ definedNames
]

{ #category : 'private' }
XSNamespaceConstraint11 >> definedNamesWith: aConstraint [

	^ isWithoutDefined
		  ifTrue: [ definedNames ]
		  ifFalse: [ aConstraint definedNames ]
]

{ #category : 'accessing' }
XSNamespaceConstraint11 >> disallowedNames [

	^ disallowedNames
]

{ #category : 'combining' }
XSNamespaceConstraint11 >> disallowing: aCollection [
	"Answer a constraint that also refuses the names of aCollection."

	^ self copy setDisallowedNames: aCollection
]

{ #category : 'comparing' }
XSNamespaceConstraint11 >> hash [

	^ super hash bitXor: disallowedNames hash
]

{ #category : 'initialization' }
XSNamespaceConstraint11 >> initialize [

	super initialize.
	disallowedNames := #(  ).
	isWithoutDefined := false.
	isWithoutSiblings := false.
	definedNames := #(  ).
	siblingNames := #(  )
]

{ #category : 'operations' }
XSNamespaceConstraint11 >> intersectionWith: aConstraint [

	| result |
	result := super intersectionWith: aConstraint.
	result setDisallowedNames: ((self disallowedNames select: [ :each | aConstraint allows: each namespace ]) union:
			 (aConstraint disallowedNames select: [ :each | self allows: each namespace ])).
	(isWithoutDefined or: [ aConstraint isWithoutDefined ]) ifTrue: [ result setDefinedNames: (self definedNamesWith: aConstraint) ].
	^ result
]

{ #category : 'testing' }
XSNamespaceConstraint11 >> isExpressible [
	"In version 1.1 each union and each intersection has a form in a schema."

	^ true
]

{ #category : 'private' }
XSNamespaceConstraint11 >> isNamespaceSubsetOf: aConstraint [

	aConstraint isAny ifTrue: [ ^ true ].
	isComplement ifFalse: [ ^ namespaces allSatisfy: [ :each | aConstraint allows: each ] ].
	^ aConstraint isComplement and: [ aConstraint namespaces allSatisfy: [ :each | namespaces includes: each ] ]
]

{ #category : 'testing' }
XSNamespaceConstraint11 >> isSubsetOf: aConstraint [
	"The rule Wildcard Subset. It compares the words ##defined and ##definedSibling, and not the names that they stand for."

	(self isNamespaceSubsetOf: aConstraint) ifFalse: [ ^ false ].
	(aConstraint disallowedNames anySatisfy: [ :each | self allowsWritten: each ]) ifTrue: [ ^ false ].
	^ (aConstraint isWithoutDefined not or: [ isWithoutDefined ]) and: [ aConstraint isWithoutSiblings not or: [ isWithoutSiblings ] ]
]

{ #category : 'testing' }
XSNamespaceConstraint11 >> isWithoutDefined [

	^ isWithoutDefined
]

{ #category : 'testing' }
XSNamespaceConstraint11 >> isWithoutSiblings [

	^ isWithoutSiblings
]

{ #category : 'accessing' }
XSNamespaceConstraint11 >> label [

	| names |
	names := (disallowedNames collect: [ :each | each asString ] as: OrderedCollection) sort.
	isWithoutDefined ifTrue: [ names add: 'the declared names' ].
	isWithoutSiblings ifTrue: [ names add: 'the names of the content model' ].
	^ names ifEmpty: [ super label ] ifNotEmpty: [ super label , ' without ' , (', ' join: names) ]
]

{ #category : 'combining' }
XSNamespaceConstraint11 >> resolvedWithSiblings: aCollection [
	"Answer a constraint for the content model whose elements have the names of aCollection."

	^ self copy setSiblingNames: aCollection
]

{ #category : 'private' }
XSNamespaceConstraint11 >> setDefinedNames: aCollection [

	isWithoutDefined := true.
	definedNames := aCollection
]

{ #category : 'private' }
XSNamespaceConstraint11 >> setDisallowedNames: aCollection [

	disallowedNames := aCollection asSet
]

{ #category : 'private' }
XSNamespaceConstraint11 >> setSiblingNames: aCollection [

	siblingNames := aCollection
]

{ #category : 'accessing' }
XSNamespaceConstraint11 >> siblingNames [

	^ siblingNames
]

{ #category : 'operations' }
XSNamespaceConstraint11 >> unionWith: aConstraint [

	| result |
	result := super unionWith: aConstraint.
	result setDisallowedNames: ((self disallowedNames reject: [ :each | aConstraint allowsWritten: each ]) union:
			 (aConstraint disallowedNames reject: [ :each | self allowsWritten: each ])).
	(isWithoutDefined and: [ aConstraint isWithoutDefined ]) ifTrue: [ result setDefinedNames: definedNames ].
	(isWithoutSiblings and: [ aConstraint isWithoutSiblings ]) ifTrue: [ result beWithoutSiblings ].
	^ result
]

{ #category : 'combining' }
XSNamespaceConstraint11 >> withoutDefined: aCollection [
	"Answer a constraint that also refuses the names that the schema declares. These are in aCollection."

	^ self copy setDefinedNames: aCollection
]

{ #category : 'combining' }
XSNamespaceConstraint11 >> withoutSiblings [
	"Answer a constraint that also refuses the names of the elements in its content model, see resolvedWithSiblings:."

	^ self copy beWithoutSiblings
]
