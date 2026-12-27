"
I hold the assertions that one step of derivation adds to a simple type. My value is an array of XSAssertion, and a value has to satisfy each of them.

(XSAssertionFacet value: { (XSAssertion on: (XSExpression on: '$value mod 2 = 0' in: XSNamespaceContext new variables: #( 'value' ))) }) accepts: (XSSimpleValue integer: 4)
"
Class {
	#name : 'XSAssertionFacet',
	#superclass : 'XSFacet',
	#category : 'XML-Schema-Facets',
	#package : 'XML-Schema',
	#tag : 'Facets'
}

{ #category : 'accessing' }
XSAssertionFacet class >> facetName [

	^ 'assertion'
]

{ #category : 'testing' }
XSAssertionFacet >> accepts: aSimpleValue [

	^ value allSatisfy: [ :each | each isTrueFor: aSimpleValue ]
]

{ #category : 'checking' }
XSAssertionFacet >> check: aSimpleValue ifInvalid: aBlock [
	"Evaluate aBlock with a rule and a reason for the first assertion that aSimpleValue does not satisfy. The rule tells apart a false assertion from one whose value nobody knows."

	value do: [ :each |
			each check: nil value: aSimpleValue ifFailed: [ :rule :reason |
					^ aBlock
						  value: (rule ifNil: [ self rule ])
						  value: (String streamContents: [ :stream | stream << reason << '. The value is ' << aSimpleValue lexical printString ]) ] ]
]

{ #category : 'accessing' }
XSAssertionFacet >> displayValue [

	^ ' and ' join: (value collect: [ :each | each expression source trimBoth ])
]

{ #category : 'explaining' }
XSAssertionFacet >> reasonFor: aSimpleValue [

	self check: aSimpleValue ifInvalid: [ :rule :reason | ^ reason ].
	^ ''
]

{ #category : 'accessing' }
XSAssertionFacet >> rule [

	^ 'cvc-assertions-valid'
]
