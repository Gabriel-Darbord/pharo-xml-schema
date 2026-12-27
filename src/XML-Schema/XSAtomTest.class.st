"
I accept the values of an atomic type, such as xs:date.
"
Class {
	#name : 'XSAtomTest',
	#superclass : 'XSItemTest',
	#instVars : [
		'type'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSAtomTest class >> type: aSimpleType [

	^ self new setType: aSimpleType
]

{ #category : 'testing' }
XSAtomTest >> accepts: anItem [

	^ anItem isNode not and: [ anItem type isDerivedFrom: type ]
]

{ #category : 'private' }
XSAtomTest >> setType: aSimpleType [

	type := aSimpleType
]
