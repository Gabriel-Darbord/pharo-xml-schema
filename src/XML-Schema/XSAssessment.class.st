"
I am what a validation found out about an element or an attribute.

My value is an XSSimpleValue, or nil when I have no simple value or a wrong one. My lexical form is the text of the document, or the default value when the document has none; then isDefault is true.
"
Class {
	#name : 'XSAssessment',
	#superclass : 'Object',
	#instVars : [
		'name',
		'lexical',
		'value',
		'declaration',
		'isDefault'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSAssessment >> asObject [
	"Answer my value as an object of Pharo, such as a number, or nil when I have none."

	^ value ifNotNil: [ value value ]
]

{ #category : 'accessing' }
XSAssessment >> declaration [

	^ declaration
]

{ #category : 'accessing' }
XSAssessment >> declaration: anObject [

	declaration := anObject
]

{ #category : 'initialization' }
XSAssessment >> initialize [

	super initialize.
	isDefault := false
]

{ #category : 'accessing' }
XSAssessment >> isDefault [

	^ isDefault
]

{ #category : 'accessing' }
XSAssessment >> isDefault: anObject [

	isDefault := anObject
]

{ #category : 'accessing' }
XSAssessment >> lexical [

	^ lexical
]

{ #category : 'accessing' }
XSAssessment >> lexical: anObject [

	lexical := anObject
]

{ #category : 'accessing' }
XSAssessment >> name [

	^ name
]

{ #category : 'accessing' }
XSAssessment >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
XSAssessment >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'evaluating' }
XSAssessment >> value [

	^ value
]

{ #category : 'accessing' }
XSAssessment >> value: anObject [

	value := anObject
]
