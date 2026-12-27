"
I know the simple types that the second part of XML Schema 1.1 defines, by their names. All of them are other objects than those of version 1.0, because a year 0 or the literal +INF makes them accept more.
	XSBuiltInTypes11 named: 'dateTimeStamp'.
	(XSBuiltInTypes11 named: 'yearMonthDuration') accepts: 'P1Y2M'. ""true""
"
Class {
	#name : 'XSBuiltInTypes11',
	#superclass : 'XSBuiltInTypes',
	#classInstVars : [
		'untypedAtomic'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'private' }
XSBuiltInTypes11 class >> addDerivedTypesTo: aDictionary [

	super addDerivedTypesTo: aDictionary.
	self
		derive: 'dateTimeStamp'
		from: 'dateTime'
		in: aDictionary
		with: { (XSExplicitTimezoneFacet value: 'required') beFixed }.
	self
		derive: 'yearMonthDuration'
		from: 'duration'
		in: aDictionary
		with: { (XSPatternFacet value: { (self regexOn: '[^DT]*') }) }.
	self
		derive: 'dayTimeDuration'
		from: 'duration'
		in: aDictionary
		with: { (XSPatternFacet value: { (self regexOn: '[^YM]*(T.*)?') }) }.
	aDictionary at: 'error' put: ((XSUnionType11 of: #(  ) under: (aDictionary at: 'anySimpleType'))
			 name: (XSName schema: 'error');
			 final: #( 'extension' 'restriction' 'list' 'union' );
			 yourself)
]

{ #category : 'private' }
XSBuiltInTypes11 class >> addPrimitiveTypesTo: aDictionary under: aSimpleType [

	| atomic |
	atomic := XSAnyAtomicType new
		          name: (XSName schema: 'anyAtomicType');
		          baseType: aSimpleType;
		          facets: { XSWhiteSpaceFacet preserve };
		          yourself.
	aDictionary at: 'anyAtomicType' put: atomic.
	super addPrimitiveTypesTo: aDictionary under: atomic
]

{ #category : 'accessing' }
XSBuiltInTypes11 class >> anyAtomicType [

	^ self named: 'anyAtomicType'
]

{ #category : 'private' }
XSBuiltInTypes11 class >> anyNamespace [

	^ XSNamespaceConstraint11 any
]

{ #category : 'accessing' }
XSBuiltInTypes11 class >> dayTimeDuration [

	^ self named: 'dayTimeDuration'
]

{ #category : 'private' }
XSBuiltInTypes11 class >> primitives [
	"Values of the types that did not change have the same primitive in both versions."

	| result |
	result := XSPrimitive primitives copy.
	#( 'dateTime' 'time' 'date' 'gYearMonth' 'gYear' 'gMonthDay' 'gDay' 'gMonth' ) do: [ :each |
		result at: each put: (XSDateTimePrimitive11 name: each template: (result at: each) template) ].
	{
		(XSDoublePrimitive11 name: 'double').
		(XSFloatPrimitive11 name: 'float').
		(XSQNamePrimitive11 name: 'QName').
		(XSQNamePrimitive11 name: 'NOTATION').
		(XSAnyURIPrimitive11 name: 'anyURI') } do: [ :each | result at: each name put: each ].
	^ result
]

{ #category : 'private' }
XSBuiltInTypes11 class >> regexOn: aString [

	^ XSRegex11 on: aString
]

{ #category : 'class initialization' }
XSBuiltInTypes11 class >> reset [

	super reset.
	untypedAtomic := nil
]

{ #category : 'accessing' }
XSBuiltInTypes11 class >> untypedAtomic [
	"The type that expressions give to a value without a type. No schema can name it, so it is not among my types."

	^ untypedAtomic ifNil: [
			  untypedAtomic := XSAtomicType new
				                   primitive: (XSUntypedPrimitive name: 'untypedAtomic');
				                   name: (XSName schema: 'untypedAtomic');
				                   baseType: self anyAtomicType;
				                   facets: { XSWhiteSpaceFacet preserve };
				                   yourself ]
]

{ #category : 'accessing' }
XSBuiltInTypes11 class >> yearMonthDuration [

	^ self named: 'yearMonthDuration'
]
