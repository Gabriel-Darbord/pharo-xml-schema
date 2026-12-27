"
I am the type hexBinary. My values are byte arrays, and their length is counted in bytes.
"
Class {
	#name : 'XSHexBinaryPrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'reading' }
XSHexBinaryPrimitive >> digitFrom: aCharacter [

	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter asInteger - 48 ].
	(aCharacter between: $A and: $F) ifTrue: [ ^ aCharacter asInteger - 55 ].
	(aCharacter between: $a and: $f) ifTrue: [ ^ aCharacter asInteger - 87 ].
	^ nil
]

{ #category : 'accessing' }
XSHexBinaryPrimitive >> facetNames [

	^ self sizeFacetNames
]

{ #category : 'values' }
XSHexBinaryPrimitive >> sizeOf: aValue [

	^ aValue size
]

{ #category : 'expressions' }
XSHexBinaryPrimitive >> stringOf: aValue [

	^ aValue hex asUppercase
]

{ #category : 'reading' }
XSHexBinaryPrimitive >> valueFrom: aString in: aContext [

	| result high low |
	aString size odd ifTrue: [ ^ nil ].
	result := ByteArray new: aString size // 2.
	1 to: result size do: [ :index |
			high := self digitFrom: (aString at: index * 2 - 1).
			low := self digitFrom: (aString at: index * 2).
			(high isNil or: [ low isNil ]) ifTrue: [ ^ nil ].
			result at: index put: high * 16 + low ].
	^ result
]
