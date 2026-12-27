"
I am a union type of XML Schema 1.1. A union that is a member of me stays one, with its own facets. In version 1.0 its members take its place.
"
Class {
	#name : 'XSUnionType11',
	#superclass : 'XSUnionType',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'testing' }
XSUnionType11 >> isErrorType [

	^ memberTypes isEmpty
]

{ #category : 'accessing' }
XSUnionType11 >> substitutableMembers [
	"A union with facets does not have all values of its members."

	^ self hasNoFacets
		  ifTrue: [ memberTypes ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'reading' }
XSUnionType11 >> typedValueFrom: aString in: aContext ifInvalid: aBlock [
	"A member that reached a limit or that needs an unsupported expression leaves the question open. So no later member is tried."

	memberTypes do: [ :each |
			| typed |
			typed := each typedValueFrom: aString in: aContext ifInvalid: [ :rule :reason |
					         (XSProblem isOpenRule: rule) ifTrue: [ ^ aBlock value: rule value: reason ].
					         nil ].
			typed ifNotNil: [ ^ self checkFacetsOf: typed ifInvalid: aBlock ] ].
	^ aBlock value: 'cvc-datatype-valid.1.2.3' value: (String streamContents: [ :stream |
			   stream << 'The value ' << aString printString << ' belongs to no member type of ' << self label ])
]
