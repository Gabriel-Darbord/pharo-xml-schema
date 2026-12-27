"
I am a value of a simple type, together with the type that gave it. For a union this is the member type that accepted the literal.

	| typed |
	typed := XSBuiltInTypes decimal typedValueFrom: '12.50'.
	typed value. ""12.50s2""
	typed type name localName. ""decimal""

Two of me are equal when the values are equal in the sense of the standard. Values of different primitive types are never equal: the string 1 is not the number 1.
"
Class {
	#name : 'XSSimpleValue',
	#superclass : 'Object',
	#instVars : [
		'type',
		'value',
		'lexical'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'computed values' }
XSSimpleValue class >> boolean: aBoolean [

	^ self type: XSBuiltInTypes11 boolean value: aBoolean
]

{ #category : 'computed values' }
XSSimpleValue class >> dayTimeDuration: aNumberOfSeconds [

	^ self type: XSBuiltInTypes11 dayTimeDuration value: (XSDuration months: 0 seconds: aNumberOfSeconds)
]

{ #category : 'computed values' }
XSSimpleValue class >> decimal: aNumber [

	^ self type: XSBuiltInTypes11 decimal value: aNumber
]

{ #category : 'computed values' }
XSSimpleValue class >> double: aFloat [

	^ self type: XSBuiltInTypes11 double value: aFloat
]

{ #category : 'computed values' }
XSSimpleValue class >> integer: anInteger [

	^ self type: XSBuiltInTypes11 integer value: anInteger
]

{ #category : 'computed values' }
XSSimpleValue class >> string: aString [

	^ self type: XSBuiltInTypes11 string value: aString
]

{ #category : 'computed values' }
XSSimpleValue class >> type: aSimpleType value: anObject [
	"Answer a value that an expression computed."

	^ self new setType: aSimpleType value: anObject lexical: nil
]

{ #category : 'instance creation' }
XSSimpleValue class >> type: aSimpleType value: anObject lexical: aString [

	^ self new setType: aSimpleType value: anObject lexical: aString
]

{ #category : 'computed values' }
XSSimpleValue class >> untyped: aString [

	^ self type: XSBuiltInTypes11 untypedAtomic value: aString
]

{ #category : 'computed values' }
XSSimpleValue class >> uri: aString [

	^ self type: (XSBuiltInTypes11 named: 'anyURI') value: aString
]

{ #category : 'computed values' }
XSSimpleValue class >> yearMonthDuration: aNumberOfMonths [

	^ self type: XSBuiltInTypes11 yearMonthDuration value: (XSDuration months: aNumberOfMonths seconds: 0)
]

{ #category : 'comparing' }
XSSimpleValue >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ type primitive == anObject type primitive and: [ self key = anObject key ] ]
]

{ #category : 'expressions' }
XSSimpleValue >> atoms [
	"Answer the values in me that cannot be divided, as an expression sees them. A value of anySimpleType has no type there."

	| result |
	result := OrderedCollection new.
	self atomsDo: [ :each |
			result add: (each type isSpecial
					 ifTrue: [ self class untyped: each lexical ]
					 ifFalse: [ each ]) ].
	^ result
]

{ #category : 'enumerating' }
XSSimpleValue >> atomsDo: aBlock [
	"Evaluate aBlock with each value that cannot be divided."

	aBlock value: self
]

{ #category : 'comparing' }
XSSimpleValue >> compare: aSimpleValue [
	"Answer -1, 0 or 1, or nil when no order is defined."

	type primitive == aSimpleValue type primitive ifFalse: [ ^ nil ].
	^ type primitive compare: value with: aSimpleValue value
]

{ #category : 'comparing expressions' }
XSSimpleValue >> comparisonErrorWith: anAtom [

	^ XSExpressionError signal: 'XPTY0004' because: ('A value of {1} cannot be compared with one of {2}' format: {
				   type label.
				   anAtom type label })
]

{ #category : 'comparing expressions' }
XSSimpleValue >> equalityKey [
	"Equal values have equal keys, but not the other way round."

	self isStringLike ifTrue: [ ^ value ].
	self isNumeric ifTrue: [
			^ (value isFloat and: [ value isNaN ])
				  ifTrue: [ 'NaN' ]
				  ifFalse: [ value asFloat ] ].
	^ type primitive family = 'duration'
		  ifTrue: [ value ]
		  ifFalse: [ type primitive keyFor: value ]
]

{ #category : 'comparing' }
XSSimpleValue >> hash [

	^ self key hash
]

{ #category : 'expressions' }
XSSimpleValue >> isDerivedFromType: aType [

	^ type isDerivedFrom: aType
]

{ #category : 'comparing expressions' }
XSSimpleValue >> isEqualTo: anAtom [
	"Answer whether two values are equal in the functions distinct-values and index-of. Values that cannot be compared are different."

	(self isSameFamilyAs: anAtom) ifFalse: [ ^ (self isStringLike and: [ anAtom isStringLike ]) and: [ value = anAtom value ] ].
	^ (self orderWith: anAtom)
		  ifNil: [ (self orderWith: self) isNil and: [ (anAtom orderWith: anAtom) isNil ] ]
		  ifNotNil: [ :order | order = 0 ]
]

{ #category : 'testing' }
XSSimpleValue >> isInteger [

	^ self isNumeric and: [ type isDerivedFrom: XSBuiltInTypes11 integer ]
]

{ #category : 'expressions' }
XSSimpleValue >> isNode [
	"In an expression I am a value, and not a node of a document."

	^ false
]

{ #category : 'expressions' }
XSSimpleValue >> isNumeric [

	^ type primitive isNumeric
]

{ #category : 'comparing expressions' }
XSSimpleValue >> isOrderedWith: anAtom [
	"Answer whether an expression can ask which one of the two is less. Durations need the same unit for that."

	type primitive hasOrder ifTrue: [ ^ true ].
	^ {
		  XSBuiltInTypes11 yearMonthDuration.
		  XSBuiltInTypes11 dayTimeDuration } anySatisfy: [ :each | (type isDerivedFrom: each) and: [ anAtom type isDerivedFrom: each ] ]
]

{ #category : 'comparing expressions' }
XSSimpleValue >> isSameFamilyAs: anAtom [

	^ type primitive family = anAtom type primitive family
]

{ #category : 'expressions' }
XSSimpleValue >> isStringLike [

	^ type primitive isStringLike
]

{ #category : 'expressions' }
XSSimpleValue >> isTrue [
	"Answer my value as a condition."

	type primitive hasTruth ifFalse: [
		XSExpressionError signal: 'FORG0006' because: ('A value of {1} is no condition' format: { type label }) ].
	^ type primitive isTrue: value
]

{ #category : 'expressions' }
XSSimpleValue >> isUntyped [

	^ type == XSBuiltInTypes11 untypedAtomic
]

{ #category : 'accessing' }
XSSimpleValue >> key [

	^ type primitive keyFor: value
]

{ #category : 'accessing' }
XSSimpleValue >> lexical [
	"The literal, with its white space normalized."

	^ lexical
]

{ #category : 'comparing expressions' }
XSSimpleValue >> orderWith: anAtom [
	"Answer -1, 0 or 1, or nil when one of the two is NaN. Both have to be of the same family. Of two kinds of numbers, the less exact one decides."

	| primitive |
	primitive := type primitive.
	(primitive isNumeric and: [ primitive rank < anAtom type primitive rank ]) ifTrue: [ primitive := anAtom type primitive ].
	^ primitive isNumeric
		  ifTrue: [ primitive orderOf: (primitive rounded: value) with: (primitive rounded: anAtom value) ]
		  ifFalse: [ primitive orderOf: value with: anAtom value ]
]

{ #category : 'expressions' }
XSSimpleValue >> primitiveName [

	^ type primitive name
]

{ #category : 'printing' }
XSSimpleValue >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: value;
		nextPut: $)
]

{ #category : 'initialization' }
XSSimpleValue >> setType: aSimpleType value: anObject lexical: aString [

	type := aSimpleType.
	value := anObject.
	lexical := aString
]

{ #category : 'accessing' }
XSSimpleValue >> size [
	"The length for the facets length, minLength and maxLength, or nil when every length is right."

	^ type primitive sizeOf: value
]

{ #category : 'expressions' }
XSSimpleValue >> string [
	"Answer my value as a string, in the form that XPath gives it."

	(#( 'QName' 'NOTATION' ) includes: self primitiveName) ifTrue: [ ^ lexical ifNil: [ value localName ] ].
	(self primitiveName = 'duration' and: [ value months = 0 and: [ value seconds = 0 ] ]) ifTrue: [
			^ (self isDerivedFromType: XSBuiltInTypes11 yearMonthDuration)
				  ifTrue: [ 'P0M' ]
				  ifFalse: [ 'PT0S' ] ].
	^ type primitive stringOf: value
]

{ #category : 'accessing' }
XSSimpleValue >> type [
	"The type that read the value. For a union it is the member type that accepted the literal."

	^ type
]

{ #category : 'evaluating' }
XSSimpleValue >> value [

	^ value
]

{ #category : 'expressions' }
XSSimpleValue >> weight [
	"About the number of characters that I need."

	^ (value isString or: [ value isArray ])
		  ifTrue: [ value size ]
		  ifFalse: [ 1 ]
]
