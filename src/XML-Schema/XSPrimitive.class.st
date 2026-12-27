"
I am a primitive datatype of the standard. My subclasses know how to read a value from its lexical form, how to compare two values, and how long a value is. The facets of a type use these answers.

	(XSPrimitive named: 'decimal') valueFrom: '12.50' in: nil

I answer nil for a string outside the lexical space.
"
Class {
	#name : 'XSPrimitive',
	#superclass : 'Object',
	#instVars : [
		'name'
	],
	#classInstVars : [
		'primitives'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'private' }
XSPrimitive class >> createPrimitives [

	^ {
		  (XSStringPrimitive name: 'string').
		  (XSBooleanPrimitive name: 'boolean').
		  (XSDecimalPrimitive name: 'decimal').
		  (XSFloatPrimitive name: 'float').
		  (XSDoublePrimitive name: 'double').
		  (XSDurationPrimitive name: 'duration').
		  (XSDateTimePrimitive name: 'dateTime' template: 'Y-M-DTt').
		  (XSDateTimePrimitive name: 'time' template: 't').
		  (XSDateTimePrimitive name: 'date' template: 'Y-M-D').
		  (XSDateTimePrimitive name: 'gYearMonth' template: 'Y-M').
		  (XSDateTimePrimitive name: 'gYear' template: 'Y').
		  (XSDateTimePrimitive name: 'gMonthDay' template: '--M-D').
		  (XSDateTimePrimitive name: 'gDay' template: '---D').
		  (XSDateTimePrimitive name: 'gMonth' template: '--M').
		  (XSHexBinaryPrimitive name: 'hexBinary').
		  (XSBase64BinaryPrimitive name: 'base64Binary').
		  (XSAnyURIPrimitive name: 'anyURI').
		  (XSQNamePrimitive name: 'QName').
		  (XSQNamePrimitive name: 'NOTATION') }
]

{ #category : 'private' }
XSPrimitive class >> name: aString [

	^ self new setName: aString
]

{ #category : 'instance creation' }
XSPrimitive class >> named: aString [
	"Answer the primitive datatype with the local name aString."

	^ XSPrimitive primitives at: aString
]

{ #category : 'accessing' }
XSPrimitive class >> primitives [
	"All primitives of the standard by their names."

	^ primitives ifNil: [ primitives := self createPrimitives collect: [ :each | each name -> each ] as: Dictionary ]
]

{ #category : 'accessing' }
XSPrimitive >> boundFacetNames [

	^ #( 'pattern' 'enumeration' 'whiteSpace' 'maxInclusive' 'maxExclusive' 'minInclusive' 'minExclusive' 'assertion' )
]

{ #category : 'values' }
XSPrimitive >> compare: aValue with: anotherValue [
	"Answer -1, 0 or 1 for two of my values, or nil when no order is defined between them."

	^ nil
]

{ #category : 'accessing' }
XSPrimitive >> facetNames [
	"Answer the names of the facets that a type derived from me can have."

	self subclassResponsibility
]

{ #category : 'expressions' }
XSPrimitive >> family [
	"The kinds of values that an expression can compare with each other have the same family."

	^ name
]

{ #category : 'expressions' }
XSPrimitive >> hasOrder [
	"Answer whether an expression can ask which one of two values of mine is less."

	^ false
]

{ #category : 'expressions' }
XSPrimitive >> hasTruth [
	"Answer whether a value of mine alone can be a condition."

	^ false
]

{ #category : 'expressions' }
XSPrimitive >> isNumeric [

	^ false
]

{ #category : 'expressions' }
XSPrimitive >> isStringLike [

	^ false
]

{ #category : 'expressions' }
XSPrimitive >> isTrue: aValue [
	"Answer the value of aValue as a condition."

	^ self subclassResponsibility
]

{ #category : 'values' }
XSPrimitive >> keyFor: aValue [
	"Answer an object that equals the key of another one of my values exactly when the standard calls the two values equal."

	^ aValue
]

{ #category : 'accessing' }
XSPrimitive >> name [
	"The local name of my type."

	^ name
]

{ #category : 'expressions' }
XSPrimitive >> orderOf: aValue with: anotherValue [
	"Answer -1, 0 or 1 for the comparisons of an expression. Answer nil for NaN, which is not even equal to itself. Values without an order can still be equal."

	^ aValue = anotherValue
		  ifTrue: [ 0 ]
		  ifFalse: [ 1 ]
]

{ #category : 'printing' }
XSPrimitive >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: name;
		nextPut: $)
]

{ #category : 'initialization' }
XSPrimitive >> setName: aString [

	name := aString
]

{ #category : 'accessing' }
XSPrimitive >> sizeFacetNames [

	^ #( 'length' 'minLength' 'maxLength' 'pattern' 'enumeration' 'whiteSpace' 'assertion' )
]

{ #category : 'values' }
XSPrimitive >> sizeOf: aValue [
	"Answer the length of a value for the facets length, minLength and maxLength. Answer nil when they accept every value."

	^ nil
]

{ #category : 'expressions' }
XSPrimitive >> stringOf: aValue [
	"Answer the form that the standard for XPath gives a value of mine when it becomes a string."

	^ aValue printString
]

{ #category : 'reading' }
XSPrimitive >> valueFrom: aString in: aContext [
	"Answer the value of a literal whose white space is already normalized. Answer nil when it is outside my lexical space. The context tells the namespaces of prefixes, and can be nil."

	self subclassResponsibility
]
