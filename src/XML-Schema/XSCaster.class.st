"
I change values into other types, as the expression ""cast as"" does. I follow the table of casts in the standard for the functions of XPath. A value that has no counterpart in the target type gives an XSExpressionError.

((XSCaster to: XSBuiltInTypes11 integer) cast: (XSSimpleValue string: ' 12 ')) value
"
Class {
	#name : 'XSCaster',
	#superclass : 'Object',
	#instVars : [
		'target',
		'context'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSCaster class >> to: aSimpleType [

	^ self new setTarget: aSimpleType
]

{ #category : 'casting' }
XSCaster >> accepts: anAtom [
	"Answer whether anAtom can be cast."

	^ [
		  self cast: anAtom.
		  true ]
		  on: XSExpressionError
		  do: [ false ]
]

{ #category : 'casting' }
XSCaster >> cast: anAtom [

	(anAtom type isDerivedFrom: target) ifTrue: [ ^ anAtom ].
	anAtom isUntyped | (anAtom primitiveName = 'string') ifTrue: [ ^ self parse: anAtom value ].
	target primitive isStringLike ifTrue: [ ^ self castToString: anAtom ].
	^ target name localName = target primitive name
		  ifTrue: [ XSSimpleValue type: target value: (self valueFrom: anAtom) ]
		  ifFalse: [ self castToDerived: anAtom ]
]

{ #category : 'casting' }
XSCaster >> castToDerived: anAtom [
	"The value has to satisfy the facets of the target."

	| base value |
	target primitive name = 'duration' ifTrue: [ ^ self castToDuration: anAtom ].
	base := XSBuiltInTypes11 named: target primitive name.
	value := (self class to: base) cast: anAtom.
	((target isDerivedFrom: XSBuiltInTypes11 integer) and: [
		 anAtom type primitive ~~ target primitive or: [ value value isInteger not ] ]) ifTrue: [
		value := XSSimpleValue integer: value value truncated ].
	^ self parse: value string
]

{ #category : 'casting' }
XSCaster >> castToDuration: anAtom [
	"The two kinds of durations keep their own part only."

	anAtom primitiveName = 'duration' ifFalse: [ ^ self refuse: anAtom ].
	^ target name localName = 'yearMonthDuration'
		  ifTrue: [ XSSimpleValue yearMonthDuration: anAtom value months ]
		  ifFalse: [ XSSimpleValue dayTimeDuration: anAtom value seconds ]
]

{ #category : 'casting' }
XSCaster >> castToString: anAtom [
	"Every value has a string, but only strings and addresses can become an address."

	(target primitive name = 'anyURI' and: [ anAtom isStringLike not ]) ifTrue: [ ^ self refuse: anAtom ].
	^ target == XSBuiltInTypes11 untypedAtomic
		  ifTrue: [ XSSimpleValue untyped: anAtom string ]
		  ifFalse: [ self parse: anAtom string ]
]

{ #category : 'private' }
XSCaster >> context: aContext [
	"The namespaces for a name in a string, or nil."

	context := aContext
]

{ #category : 'casting' }
XSCaster >> dateFrom: anAtom [
	"A date or a part of it, from a dateTime or a date."

	| source primitive |
	primitive := target primitive.
	source := anAtom type primitive.
	(#( 'dateTime' 'time' 'date' 'gYearMonth' 'gYear' 'gMonthDay' 'gDay' 'gMonth' ) includes: primitive name) ifFalse: [
		^ self refuse: anAtom ].
	(source name = 'date' and: [ primitive name = 'time' ]) ifTrue: [ ^ self refuse: anAtom ].
	^ anAtom value withTemplate: primitive template
]

{ #category : 'casting' }
XSCaster >> numberFrom: anAtom [

	| value |
	anAtom primitiveName = 'boolean' ifTrue: [
			^ target primitive rounded: (anAtom value
					   ifTrue: [ 1 ]
					   ifFalse: [ 0 ]) ].
	anAtom isNumeric ifFalse: [ ^ self refuse: anAtom ].
	value := anAtom value.
	(target primitive name = 'decimal' and: [ value isFloat ]) ifTrue: [
			(value isNaN or: [ value isInfinite ]) ifTrue: [
				XSExpressionError signal: 'FOCA0002' because: ('{1} is no decimal number' format: { anAtom string }) ].
			value := value asTrueFraction ].
	^ target primitive rounded: value
]

{ #category : 'private' }
XSCaster >> parse: aString [

	^ target typedValueFrom: aString in: context ifInvalid: [ :rule :reason | XSExpressionError signal: 'FORG0001' because: reason ]
]

{ #category : 'private' }
XSCaster >> refuse: anAtom [

	^ XSExpressionError signal: 'XPTY0004' because: ('A value of {1} cannot become one of {2}' format: {
				   anAtom type label.
				   target label })
]

{ #category : 'private' }
XSCaster >> setTarget: aSimpleType [

	target := aSimpleType
]

{ #category : 'casting' }
XSCaster >> valueFrom: anAtom [
	"Answer the value of anAtom in the primitive type of the target."

	| primitive source |
	primitive := target primitive.
	source := anAtom type primitive.
	source == primitive ifTrue: [ ^ anAtom value ].
	primitive isNumeric ifTrue: [ ^ self numberFrom: anAtom ].
	(primitive name = 'boolean' and: [ source isNumeric ]) ifTrue: [ ^ source isTrue: anAtom value ].
	(#( 'dateTime' 'date' ) includes: source name) ifTrue: [ ^ self dateFrom: anAtom ].
	(source name = 'hexBinary' and: [ primitive name = 'base64Binary' ]) ifTrue: [ ^ anAtom value ].
	(source name = 'base64Binary' and: [ primitive name = 'hexBinary' ]) ifTrue: [ ^ anAtom value ].
	^ self refuse: anAtom
]
