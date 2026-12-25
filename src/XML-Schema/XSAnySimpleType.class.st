"
I am the type anySimpleType, from which all simple types derive. I accept every string.
"
Class {
	#name : 'XSAnySimpleType',
	#superclass : 'XSSimpleType',
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSAnySimpleType >> baseType [

	^ XSBuiltInTypes anyType
]

{ #category : 'accessing' }
XSAnySimpleType >> facetNames [

	^ #(  )
]

{ #category : 'testing' }
XSAnySimpleType >> isAnySimpleType [

	^ true
]

{ #category : 'accessing' }
XSAnySimpleType >> primitive [
	"Compare my values as strings."

	^ XSPrimitive named: 'string'
]

{ #category : 'reading' }
XSAnySimpleType >> typedValueFrom: aString in: aContext ifInvalid: aBlock [

	^ XSSimpleValue type: self value: aString lexical: aString
]

{ #category : 'accessing' }
XSAnySimpleType >> variety [

	^ 'absent'
]
