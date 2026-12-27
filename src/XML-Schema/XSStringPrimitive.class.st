"
I am the type string. Every string is its own value.
"
Class {
	#name : 'XSStringPrimitive',
	#superclass : 'XSPrimitive',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSStringPrimitive >> facetNames [

	^ self sizeFacetNames
]

{ #category : 'expressions' }
XSStringPrimitive >> family [

	^ 'string'
]

{ #category : 'expressions' }
XSStringPrimitive >> hasOrder [

	^ true
]

{ #category : 'expressions' }
XSStringPrimitive >> hasTruth [

	^ true
]

{ #category : 'expressions' }
XSStringPrimitive >> isStringLike [

	^ true
]

{ #category : 'expressions' }
XSStringPrimitive >> isTrue: aValue [

	^ aValue isNotEmpty
]

{ #category : 'expressions' }
XSStringPrimitive >> orderOf: aValue with: anotherValue [
	"The order of the codes of the characters."

	| first second |
	1 to: (aValue size min: anotherValue size) do: [ :index |
			first := (aValue at: index) asInteger.
			second := (anotherValue at: index) asInteger.
			first = second ifFalse: [ ^ (first - second) sign ] ].
	^ (aValue size - anotherValue size) sign
]

{ #category : 'values' }
XSStringPrimitive >> sizeOf: aValue [

	^ aValue size
]

{ #category : 'expressions' }
XSStringPrimitive >> stringOf: aValue [
	^ aValue
]

{ #category : 'reading' }
XSStringPrimitive >> valueFrom: aString in: aContext [

	^ aString
]
