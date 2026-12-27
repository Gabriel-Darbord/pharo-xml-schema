"
I am the type base64Binary. My values are byte arrays, and their length is counted in bytes.
"
Class {
	#name : 'XSBase64BinaryPrimitive',
	#superclass : 'XSHexBinaryPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'reading' }
XSBase64BinaryPrimitive >> codeOf: aCharacter [

	(aCharacter between: $A and: $Z) ifTrue: [ ^ aCharacter asInteger - 65 ].
	(aCharacter between: $a and: $z) ifTrue: [ ^ aCharacter asInteger - 71 ].
	(aCharacter between: $0 and: $9) ifTrue: [ ^ aCharacter asInteger + 4 ].
	aCharacter = $+ ifTrue: [ ^ 62 ].
	aCharacter = $/ ifTrue: [ ^ 63 ].
	^ nil
]

{ #category : 'expressions' }
XSBase64BinaryPrimitive >> stringOf: aValue [

	^ aValue base64Encoded copyWithoutAll: String crlf
]

{ #category : 'reading' }
XSBase64BinaryPrimitive >> valueFrom: aString in: aContext [
	"Spaces can stand between any two characters. The bits that the last character has too many are 0."

	| characters padding codes result bits |
	characters := aString reject: [ :each | each = Character space ].
	characters size \\ 4 = 0 ifFalse: [ ^ nil ].
	padding := (characters endsWith: '==')
		           ifTrue: [ 2 ]
		           ifFalse: [
				           (characters endsWith: '=')
					           ifTrue: [ 1 ]
					           ifFalse: [ 0 ] ].
	codes := (characters allButLast: padding) asArray collect: [ :each | self codeOf: each ].
	(codes includes: nil) ifTrue: [ ^ nil ].
	result := ByteArray new: characters size // 4 * 3 - padding.
	bits := 0.
	codes withIndexDo: [ :code :index |
			bits := (bits << 6 bitOr: code) bitAnd: 16rFFFF.
			index \\ 4 = 1 ifFalse: [
					| unused |
					unused := index * 6 \\ 8.
					result at: index * 6 // 8 put: (bits >> unused bitAnd: 255) ] ].
	^ (bits bitAnd: (#( 0 3 15 ) at: padding + 1)) = 0 ifTrue: [ result ]
]
