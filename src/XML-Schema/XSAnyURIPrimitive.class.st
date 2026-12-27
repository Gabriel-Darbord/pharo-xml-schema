"
I am the type anyURI. My values are strings.

A character that a URI cannot hold is allowed, because it stands for its escaped form. What remains is the general syntax of RFC 2396, with the brackets of RFC 2732. The rules of the single schemes are not checked, as the standard asks.
"
Class {
	#name : 'XSAnyURIPrimitive',
	#superclass : 'XSPrimitive',
	#classInstVars : [
		'regex'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSAnyURIPrimitive class >> pattern [
	"Answer the grammar of a URI reference after RFC 2396 and RFC 2732. Characters that a URI cannot hold count as escaped."

	| path authority query |
	path := '([^#%?\[\]]|%[0-9A-Fa-f]{2})*'.
	query := '([^#%]|%[0-9A-Fa-f]{2})*'.
	authority := '([^/?#%\[\]]|%[0-9A-Fa-f]{2})*(\[[0-9A-Fa-f:.]+\](:[0-9]*)?)?'.
	^ String streamContents: [ :stream |
			  stream << '(' << '([A-Za-z][A-Za-z0-9+\-.]*:)?//' << authority << '(/' << path << ')?(\?' << query << ')?'
			  << '|[A-Za-z][A-Za-z0-9+\-.]*:([^#%/\[\]]|%[0-9A-Fa-f]{2})' << query
			  << '|([A-Za-z][A-Za-z0-9+\-.]*:)?/([^/#%?\[\]]|%[0-9A-Fa-f]{2})' << path << '(\?' << query << ')?'
			  << '|([A-Za-z][A-Za-z0-9+\-.]*:)?/(\?' << query << ')?' << '|(([^:/#%?\[\]]|%[0-9A-Fa-f]{2})+(/' << path << ')?)?(\?'
			  << query << ')?' << ')(#' << query << ')?' ]
]

{ #category : 'accessing' }
XSAnyURIPrimitive class >> regex [

	^ regex ifNil: [ regex := XSRegex on: self pattern ]
]

{ #category : 'accessing' }
XSAnyURIPrimitive >> facetNames [

	^ self sizeFacetNames
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> family [

	^ 'string'
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> hasOrder [

	^ true
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> hasTruth [

	^ true
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> isStringLike [

	^ true
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> isTrue: aValue [

	^ aValue isNotEmpty
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> orderOf: aValue with: anotherValue [

	^ (XSPrimitive named: 'string') orderOf: aValue with: anotherValue
]

{ #category : 'values' }
XSAnyURIPrimitive >> sizeOf: aValue [

	^ aValue size
]

{ #category : 'expressions' }
XSAnyURIPrimitive >> stringOf: aValue [
	^ aValue
]

{ #category : 'reading' }
XSAnyURIPrimitive >> valueFrom: aString in: aContext [

	^ (self class regex matches: aString) ifTrue: [ aString ]
]
