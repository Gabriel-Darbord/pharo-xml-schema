"
I hold the values that one identity constraint collects below an element. For a key and a unique I find values that come twice. For a keyref I keep the values that still need a key.
"
Class {
	#name : 'XSIdentityTable',
	#superclass : 'Object',
	#instVars : [
		'constraint',
		'keys',
		'references',
		'openRows'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'reading' }
XSIdentityTable >> addRow: aRow [
	"A broken row can be the one that a keyref asks for. So the missing one is not reported."

	aRow isBroken ifTrue: [ ^ aRow element beIncomplete ].
	aRow isWithoutGaps ifFalse: [
			^ constraint isKey ifTrue: [
					  aRow element problem: 'cvc-identity-constraint.4.2.1' reason: ('The key {1} needs a value for {2}' format: {
								   constraint name localName.
								   aRow missingFields }) ] ].
	constraint isKeyref ifTrue: [ ^ references add: aRow ].
	(keys includesKey: aRow keySequence) ifTrue: [ ^ self refuse: aRow ].
	keys at: aRow keySequence put: aRow element serial
]

{ #category : 'accessing' }
XSIdentityTable >> constraint [

	^ constraint
]

{ #category : 'reading' }
XSIdentityTable >> enter: anAssessment names: aCollection [
	"An element begins. aCollection has the names on the way to it."

	(constraint selector matches: aCollection) ifTrue: [
		openRows add: (XSIdentityRow new setTable: self element: anAssessment depth: aCollection size) ].
	openRows do: [ :each | each enter: anAssessment names: aCollection ]
]

{ #category : 'accessing' }
XSIdentityTable >> keys [
	"The key sequences that I found, each one with the number of its element."

	^ keys
]

{ #category : 'reading' }
XSIdentityTable >> leave: anAssessment [

	openRows do: [ :each | each leave: anAssessment ].
	(openRows isNotEmpty and: [ openRows last element == anAssessment ]) ifTrue: [ self addRow: openRows removeLast ]
]

{ #category : 'reading' }
XSIdentityTable >> refuse: aRow [

	aRow element
		problem: (constraint isKey
				 ifTrue: [ 'cvc-identity-constraint.4.2.2' ]
				 ifFalse: [ 'cvc-identity-constraint.4.1' ])
		reason: ('The value ''{1}'' of {2} comes twice' format: {
					 aRow label.
					 constraint name localName })
]

{ #category : 'ending' }
XSIdentityTable >> resolveIn: anAssessment [
	"All of my element is read. Report the references that no key belongs to."

	| known |
	known := anAssessment keysFor: constraint refer.
	references do: [ :each |
			(known at: each keySequence ifAbsent: [ 0 ]) = 0 ifTrue: [
					each element
						addReferenceProblem: 'cvc-identity-constraint.4.3'
						reason: ('No element has the key ''{1}'' that {2} asks for' format: {
									 each label.
									 constraint name localName }) ] ]
]

{ #category : 'initialization' }
XSIdentityTable >> setConstraint: aConstraint [

	constraint := aConstraint.
	keys := Dictionary new.
	references := OrderedCollection new.
	openRows := OrderedCollection new
]

{ #category : 'reading' }
XSIdentityTable >> skip: anAssessment [
	"Nothing in this element is checked. When this is so because its type is not known, a field can be there."

	anAssessment openRule ifNotNil: [ openRows do: [ :each | each beBroken ] ]
]
