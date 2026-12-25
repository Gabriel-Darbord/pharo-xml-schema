"
I am a constraint on the values of a simple type, one of the constraining facets of the standard. My subclasses are the single facets.

I say whether a value is allowed, and whether I may stand in a type that is derived from another one with its own facets.
"
Class {
	#name : 'XSFacet',
	#superclass : 'Object',
	#instVars : [
		'value',
		'isFixed'
	],
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSFacet class >> facetName [
	"The name of the facet in a schema document. An abstract class has none."

	^ nil
]

{ #category : 'accessing' }
XSFacet class >> named: aString [
	"Answer the class for a facet name such as 'maxLength', or nil when there is no such facet."

	^ XSFacet allSubclasses detect: [ :each | each facetName = aString ] ifNone: [ nil ]
]

{ #category : 'instance creation' }
XSFacet class >> value: anObject [

	^ self new value: anObject
]

{ #category : 'testing' }
XSFacet >> accepts: aSimpleValue [

	self subclassResponsibility
]

{ #category : 'accessing' }
XSFacet >> beFixed [
	"No type that derives from mine can change me."

	isFixed := true
]

{ #category : 'checking' }
XSFacet >> checkAgainst: aFacet ifInvalid: aBlock [
	"Check that I only restrict aFacet, the same facet of the base type."

	
]

{ #category : 'checking' }
XSFacet >> checkIn: aSimpleType ifInvalid: aBlock [
	"Check me as a facet of the derivation step of aSimpleType. Evaluate aBlock with the rule and the reason for every rule that I break."

	(aSimpleType baseType facetNamed: self name) ifNotNil: [ :inherited |
			(inherited isFixed and: [ (self hasSameValueAs: inherited) not ]) ifTrue: [
					aBlock
						value: self restrictionRule
						value:
						(String streamContents: [ :stream |
							 stream << 'The base type fixes the facet ' << self name << ' to ' << inherited displayValue ]) ].
			self checkAgainst: inherited ifInvalid: aBlock ].
	self checkWithOthersIn: aSimpleType ifInvalid: aBlock
]

{ #category : 'checking' }
XSFacet >> checkWithOthersIn: aSimpleType ifInvalid: aBlock [
	"Check that I go together with the other facets of aSimpleType."

	
]

{ #category : 'accessing' }
XSFacet >> displayValue [
	"My value as a string for people."

	^ value printString
]

{ #category : 'testing' }
XSFacet >> hasSameValueAs: aFacet [

	^ value = aFacet value
]

{ #category : 'initialization' }
XSFacet >> initialize [

	super initialize.
	isFixed := false
]

{ #category : 'testing' }
XSFacet >> isFixed [

	^ isFixed
]

{ #category : 'accessing' }
XSFacet >> name [

	^ self class facetName
]

{ #category : 'printing' }
XSFacet >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self displayValue;
		nextPut: $)
]

{ #category : 'explaining' }
XSFacet >> reasonFor: aSimpleValue [
	"Say in a sentence why I do not accept aSimpleValue."

	self subclassResponsibility
]

{ #category : 'accessing' }
XSFacet >> restrictionRule [
	"The rule that a type breaks when it uses me against the facets of its base type."

	^ self name , '-valid-restriction'
]

{ #category : 'accessing' }
XSFacet >> rule [
	"The rule that a value breaks when I do not accept it."

	^ String streamContents: [ :stream | stream << 'cvc-' << self name << '-valid' ]
]

{ #category : 'evaluating' }
XSFacet >> value [

	^ value
]

{ #category : 'accessing' }
XSFacet >> value: anObject [

	value := anObject
]
