"
I am the type QName, and also NOTATION. My values are expanded names, see XSName. The prefix needs the namespaces that are declared around the literal.
"
Class {
	#name : 'XSQNamePrimitive',
	#superclass : 'XSPrimitive',
	#classInstVars : [
		'regex'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSQNamePrimitive class >> regex [

	^ regex ifNil: [ regex := self regexClass on: '[\i-[:]][\c-[:]]*(:[\i-[:]][\c-[:]]*)?' ]
]

{ #category : 'private' }
XSQNamePrimitive class >> regexClass [

	^ XSRegex
]

{ #category : 'accessing' }
XSQNamePrimitive >> facetNames [

	^ self sizeFacetNames
]

{ #category : 'reading' }
XSQNamePrimitive >> valueFrom: aString in: aContext [

	(self class regex matches: aString) ifFalse: [ ^ nil ].
	^ (aContext ifNil: [ XSNamespaceContext new ]) resolve: aString
]
