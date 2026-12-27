"
I am a simple type whose values come from several member types. The first member type that accepts a literal gives the value.
"
Class {
	#name : 'XSUnionType',
	#superclass : 'XSSimpleType',
	#instVars : [
		'memberTypes'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSUnionType class >> of: aCollection [
	"Answer the type for the values of the simple types of aCollection."

	^ self of: aCollection under: XSBuiltInTypes anySimpleType
]

{ #category : 'instance creation' }
XSUnionType class >> of: aCollection under: anySimpleType [

	^ self new
		  memberTypes: aCollection asArray;
		  baseType: anySimpleType;
		  facets: #(  );
		  yourself
]

{ #category : 'accessing' }
XSUnionType >> facetNames [

	^ #( 'pattern' 'enumeration' 'assertion' )
]

{ #category : 'testing' }
XSUnionType >> hasID [

	^ memberTypes anySatisfy: [ :each | each hasID ]
]

{ #category : 'testing' }
XSUnionType >> holdsLists [

	^ memberTypes anySatisfy: [ :each | each holdsLists ]
]

{ #category : 'testing' }
XSUnionType >> isDerivedFromID [
	"A list or a union with ID in it does not derive from ID."

	^ false
]

{ #category : 'testing' }
XSUnionType >> isUnion [

	^ true
]

{ #category : 'accessing' }
XSUnionType >> memberTypes [

	^ memberTypes
]

{ #category : 'accessing' }
XSUnionType >> memberTypes: anArray [

	memberTypes := anArray
]

{ #category : 'accessing' }
XSUnionType >> primitive [

	^ nil
]

{ #category : 'accessing' }
XSUnionType >> substitutableMembers [
	^ memberTypes
]

{ #category : 'reading' }
XSUnionType >> typedValueFrom: aString in: aContext ifInvalid: aBlock [

	memberTypes do: [ :each |
			| typed |
			typed := each typedValueFrom: aString in: aContext ifInvalid: [ :rule :reason | nil ].
			typed ifNotNil: [ ^ self checkFacetsOf: typed ifInvalid: aBlock ] ].
	^ aBlock value: 'cvc-datatype-valid.1.2.3' value: (String streamContents: [ :stream |
			   stream << 'The value ' << aString printString << ' belongs to no member type of ' << self label ])
]

{ #category : 'accessing' }
XSUnionType >> variety [

	^ 'union'
]
