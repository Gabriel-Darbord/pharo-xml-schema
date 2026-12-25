"
I am a simple type whose values cannot be divided. My primitive reads them and compares them.
"
Class {
	#name : 'XSAtomicType',
	#superclass : 'XSSimpleType',
	#instVars : [
		'primitive',
		'identityKind'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSAtomicType >> facetNames [

	^ primitive facetNames
]

{ #category : 'accessing' }
XSAtomicType >> identityKind [

	^ identityKind
]

{ #category : 'accessing' }
XSAtomicType >> identityKind: aString [

	identityKind := aString
]

{ #category : 'testing' }
XSAtomicType >> isAtomic [

	^ true
]

{ #category : 'testing' }
XSAtomicType >> needsEnumeration [

	^ primitive name = 'NOTATION' and: [ (self facetNamed: 'enumeration') isNil ]
]

{ #category : 'accessing' }
XSAtomicType >> primitive [

	^ primitive
]

{ #category : 'accessing' }
XSAtomicType >> primitive: aPrimitive [

	primitive := aPrimitive
]

{ #category : 'accessing' }
XSAtomicType >> readableName [
	"The name of the nearest built-in type, for messages."

	| type |
	type := self.
	[ type name isNotNil and: [ type name namespace = XSName schemaNamespace ] ] whileFalse: [ type := type baseType ].
	^ type name localName
]

{ #category : 'reading' }
XSAtomicType >> typedValueFrom: aString in: aContext ifInvalid: aBlock [

	| literal value |
	literal := whiteSpace normalize: aString.
	value := primitive valueFrom: literal in: aContext.
	value ifNil: [
			^ aBlock
				  value: 'cvc-datatype-valid.1.2.1'
				  value:
				  (String streamContents: [ :stream | stream << 'The value ' << literal printString << ' is no ' << self readableName ]) ].
	^ self checkFacetsOf: (XSSimpleValue type: self value: value lexical: literal) ifInvalid: aBlock
]

{ #category : 'accessing' }
XSAtomicType >> variety [

	^ 'atomic'
]
