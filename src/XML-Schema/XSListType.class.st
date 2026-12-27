"
I am a simple type whose values are lists. White space separates the items in the literal.
"
Class {
	#name : 'XSListType',
	#superclass : 'XSSimpleType',
	#instVars : [
		'itemType'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSListType class >> of: aSimpleType [
	"Answer the type for lists of values of aSimpleType."

	^ self of: aSimpleType under: XSBuiltInTypes anySimpleType
]

{ #category : 'instance creation' }
XSListType class >> of: aSimpleType under: anySimpleType [

	^ self new
		  itemType: aSimpleType;
		  baseType: anySimpleType;
		  facets: { XSWhiteSpaceFacet collapse beFixed };
		  yourself
]

{ #category : 'accessing' }
XSListType >> facetNames [

	^ #( 'length' 'minLength' 'maxLength' 'pattern' 'enumeration' 'whiteSpace' 'assertion' )
]

{ #category : 'testing' }
XSListType >> hasID [

	^ itemType hasID
]

{ #category : 'testing' }
XSListType >> isDerivedFromID [
	"A list or a union with ID in it does not derive from ID."

	^ false
]

{ #category : 'testing' }
XSListType >> isList [

	^ true
]

{ #category : 'accessing' }
XSListType >> itemType [

	^ itemType
]

{ #category : 'accessing' }
XSListType >> itemType: aSimpleType [

	itemType := aSimpleType
]

{ #category : 'accessing' }
XSListType >> primitive [
	"A list has no primitive type. Its values compare by their items."

	^ nil
]

{ #category : 'reading' }
XSListType >> typedValueFrom: aString in: aContext ifInvalid: aBlock [

	| literal items |
	literal := whiteSpace normalize: aString.
	items := (literal substrings: ' ') asArray collect: [ :each |
		         itemType typedValueFrom: each in: aContext ifInvalid: [ :rule :reason | ^ aBlock value: rule value: reason ] ].
	^ self checkFacetsOf: (XSListValue type: self items: items lexical: literal) ifInvalid: aBlock
]

{ #category : 'accessing' }
XSListType >> variety [

	^ 'list'
]
