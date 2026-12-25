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

{ #category : 'values' }
XSStringPrimitive >> sizeOf: aValue [

	^ aValue size
]

{ #category : 'reading' }
XSStringPrimitive >> valueFrom: aString in: aContext [

	^ aString
]
