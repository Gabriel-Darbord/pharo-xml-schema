"
I ask whether a condition holds for some item or for every item of a sequence: every $x in a satisfies $x > 1.
"
Class {
	#name : 'XSQuantifiedNode',
	#superclass : 'XSLoopNode',
	#instVars : [
		'isUniversal'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'private' }
XSQuantifiedNode >> beUniversal [

	isUniversal := true
]

{ #category : 'evaluating' }
XSQuantifiedNode >> evaluateIn: aFocus [

	^ { (XSSimpleValue boolean: (self isTrueIn: aFocus)) }
]

{ #category : 'initialization' }
XSQuantifiedNode >> initialize [

	super initialize.
	isUniversal := false
]

{ #category : 'evaluating' }
XSQuantifiedNode >> isTrueIn: aFocus [

	(domain itemsIn: aFocus) do: [ :each |
		(body isTrueIn: (aFocus bind: variable to: { each })) = isUniversal ifFalse: [ ^ isUniversal not ] ].
	^ isUniversal
]
