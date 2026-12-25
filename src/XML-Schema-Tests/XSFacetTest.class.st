"
I test the facets, on values and against the facets of a base type.
"
Class {
	#name : 'XSFacetTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Datatypes',
	#package : 'XML-Schema-Tests',
	#tag : 'Datatypes'
}

{ #category : 'asserting' }
XSFacetTest >> assert: aBlock breaks: aRule [

	self should: aBlock raise: XSInvalidValue withExceptionDo: [ :error | self assert: error rule equals: aRule ]
]

{ #category : 'running' }
XSFacetTest >> restrict: aType with: aCollection [

	^ aType restrictedWith: (Array streamContents: [ :stream |
				   aCollection pairsDo: [ :facetName :value |
						   | class |
						   class := XSFacet named: facetName.
						   stream nextPut: (class value: ((class inheritsFrom: XSBoundFacet)
									     ifTrue: [ aType typedValueFrom: value ]
									     ifFalse: [
											     facetName = 'enumeration'
												     ifTrue: [ value collect: [ :each | aType typedValueFrom: each ] ]
												     ifFalse: [ value ] ])) ] ])
]

{ #category : 'tests - values' }
XSFacetTest >> testBounds [

	| type |
	type := self type: 'decimal' with: #( 'minInclusive' '1' 'maxExclusive' '2' ).
	self assert: (type accepts: '1.0').
	self assert: (type accepts: '1.999').
	self assert: [ type valueOf: '0.999' ] breaks: 'cvc-minInclusive-valid'.
	self assert: [ type valueOf: '2.0' ] breaks: 'cvc-maxExclusive-valid'
]

{ #category : 'tests - restriction' }
XSFacetTest >> testBoundsOnlyBecomeNarrower [

	| base |
	base := self type: 'integer' with: #( 'minInclusive' '10' 'maxExclusive' '20' ).
	self restrict: base with: #( 'minInclusive' '10' 'maxInclusive' '19' ).
	self
		assert: [ self restrict: XSBuiltInTypes integer with: #( 'minInclusive' '3' 'maxInclusive' '2' ) ]
		breaks: 'minInclusive-less-than-equal-to-maxInclusive'.
	self
		assert: [ self restrict: XSBuiltInTypes integer with: #( 'minInclusive' '3' 'maxExclusive' '3' ) ]
		breaks: 'minInclusive-less-than-maxExclusive'.
	self
		assert: [ self restrict: XSBuiltInTypes integer with: #( 'minExclusive' '3' 'maxInclusive' '3' ) ]
		breaks: 'minExclusive-less-than-maxInclusive'.
	self
		assert: [ self restrict: XSBuiltInTypes integer with: #( 'minInclusive' '3' 'minExclusive' '3' ) ]
		breaks: 'minInclusive-minExclusive'.
	self
		assert: [ self restrict: XSBuiltInTypes integer with: #( 'maxInclusive' '3' 'maxExclusive' '3' ) ]
		breaks: 'maxInclusive-maxExclusive'.
	self
		assert: [ base restrictedWith: { (XSMinInclusiveFacet value: (XSBuiltInTypes integer typedValueFrom: '9')) } ]
		breaks: 'minInclusive-valid-restriction'.
	self
		assert: [ base restrictedWith: { (XSMaxExclusiveFacet value: (XSBuiltInTypes integer typedValueFrom: '21')) } ]
		breaks: 'maxExclusive-valid-restriction'
]

{ #category : 'tests - values' }
XSFacetTest >> testBoundsWithoutOrder [
	"The length of a month is open, so 30 days are not known to be less than a month."

	| type |
	type := self type: 'duration' with: #( 'maxInclusive' 'P1M' ).
	self assert: (type accepts: 'P27D').
	self assert: (type accepts: 'P1M').
	self deny: (type accepts: 'P30D').
	self deny: ((self type: 'double' with: #( 'minInclusive' '0' )) accepts: 'NaN').
	self assert: ((self type: 'double' with: #( 'minInclusive' 'NaN' )) accepts: 'NaN')
]

{ #category : 'tests - values' }
XSFacetTest >> testDigits [

	| type |
	type := self type: 'decimal' with: #( 'totalDigits' 4 'fractionDigits' 2 ).
	#( '12.34' '0012.3400' '1234' '-0.01' '0' ) do: [ :each | self assert: (type accepts: each) description: each ].
	self assert: [ type valueOf: '12345' ] breaks: 'cvc-totalDigits-valid'.
	self assert: [ type valueOf: '1.234' ] breaks: 'cvc-fractionDigits-valid'
]

{ #category : 'tests - values' }
XSFacetTest >> testEnumerationComparesValues [

	| type |
	type := self type: 'decimal' with: #( 'enumeration' #( '1' '2.50' ) ).
	self assert: (type accepts: '1.0').
	self assert: (type accepts: '2.5').
	self assert: [ type valueOf: '3' ] breaks: 'cvc-enumeration-valid'
]

{ #category : 'tests - restriction' }
XSFacetTest >> testFacetsThatDoNotApply [

	self assert: [ self type: 'string' with: #( 'minInclusive' 'a' ) ] breaks: 'cos-applicable-facets'.
	self assert: [ self type: 'integer' with: #( 'length' 2 ) ] breaks: 'cos-applicable-facets'.
	self assert: [ self type: 'boolean' with: #( 'enumeration' #( 'true' ) ) ] breaks: 'cos-applicable-facets'
]

{ #category : 'tests - restriction' }
XSFacetTest >> testFixedFacet [

	self assert: [ self type: 'integer' with: #( 'whiteSpace' 'preserve' ) ] breaks: 'whiteSpace-valid-restriction'.
	self assert: (self type: 'integer' with: #( 'fractionDigits' 0 )) isSimpleType
]

{ #category : 'tests - values' }
XSFacetTest >> testLengthCountsWhatTheTypeSays [

	self assert: ((self type: 'string' with: #( 'length' 3 )) accepts: 'abc').
	self assert: ((self type: 'hexBinary' with: #( 'length' 3 )) accepts: 'ababab').
	self assert: ((self type: 'NMTOKENS' with: #( 'length' 3 )) accepts: 'abc d efg').
	self assert: ((self type: 'QName' with: #( 'length' 3 )) accepts: 'a').
	self assert: [ (self type: 'string' with: #( 'maxLength' 3 )) valueOf: 'abcd' ] breaks: 'cvc-maxLength-valid'.
	self assert: [ (self type: 'string' with: #( 'minLength' 3 )) valueOf: 'ab' ] breaks: 'cvc-minLength-valid'
]

{ #category : 'tests - restriction' }
XSFacetTest >> testLengths [

	| base |
	base := self type: 'string' with: #( 'minLength' 2 'maxLength' 5 ).
	self assert: ((self restrict: base with: #( 'length' 3 )) accepts: 'abc').
	self assert: [ self restrict: base with: #( 'minLength' 1 ) ] breaks: 'minLength-valid-restriction'.
	self assert: [ self restrict: base with: #( 'maxLength' 6 ) ] breaks: 'maxLength-valid-restriction'.
	self assert: [ self restrict: base with: #( 'minLength' 6 ) ] breaks: 'minLength-less-than-equal-to-maxLength'.
	self assert: [ self restrict: base with: #( 'length' 6 ) ] breaks: 'length-minLength-maxLength'.
	self assert: [ self type: 'string' with: #( 'length' 3 'minLength' 2 ) ] breaks: 'length-minLength-maxLength'.
	self
		assert: [ self restrict: (self type: 'string' with: #( 'length' 3 )) with: #( 'length' 4 ) ]
		breaks: 'length-valid-restriction'
]

{ #category : 'tests - values' }
XSFacetTest >> testListOfUnion [

	| type |
	type := XSListType of: (XSUnionType of: {
				         XSBuiltInTypes integer.
				         XSBuiltInTypes boolean.
				         XSBuiltInTypes token }).
	self assert: (type valueOf: '1 true x') equals: #( 1 true 'x' )
]

{ #category : 'tests - values' }
XSFacetTest >> testPatternsOfOneStepAreAlternatives [

	| type |
	type := self type: 'token' with: {
			        'pattern'.
			        {
				        (XSRegex on: 'a+').
				        (XSRegex on: 'b+') } }.
	self assert: (type accepts: 'aa').
	self assert: (type accepts: 'b').
	type := self restrict: type with: {
			        'pattern'.
			        { (XSRegex on: '..') } }.
	self assert: (type accepts: 'aa').
	self assert: [ type valueOf: 'b' ] breaks: 'cvc-pattern-valid'.
	self assert: [ type valueOf: 'ab' ] breaks: 'cvc-pattern-valid'
]

{ #category : 'tests - values' }
XSFacetTest >> testUnionTakesTheFirstMember [

	| type typed |
	type := XSUnionType of: {
			        XSBuiltInTypes integer.
			        XSBuiltInTypes string }.
	typed := type typedValueFrom: ' 7 '.
	self assert: typed value equals: 7.
	self assert: typed type identicalTo: XSBuiltInTypes integer.
	self assert: (type valueOf: ' x ') equals: ' x '.
	type := XSUnionType of: {
			        XSBuiltInTypes integer.
			        XSBuiltInTypes boolean }.
	self assert: [ type valueOf: 'x' ] breaks: 'cvc-datatype-valid.1.2.3'
]

{ #category : 'running' }
XSFacetTest >> type: aTypeName with: aCollection [
	"Answer a restriction of a built-in type. The collection alternates between the name of a facet and its value."

	^ self restrict: (XSBuiltInTypes named: aTypeName) with: aCollection
]
