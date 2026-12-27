"
I am the type anySimpleType, from which all simple types derive. I accept every string.
"
Class {
	#name : 'XSAnySimpleType',
	#superclass : 'XSSimpleType',
	#instVars : [
		'anyType'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSAnySimpleType >> anyType: aComplexType [
	"The type anyType of the same version of the standard. I derive from it."

	anyType := aComplexType
]

{ #category : 'accessing' }
XSAnySimpleType >> baseType [

	^ anyType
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
