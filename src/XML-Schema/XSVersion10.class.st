"
I am XML Schema 1.0 in its second edition, https://www.w3.org/TR/xmlschema-1/ and https://www.w3.org/TR/xmlschema-2/.
	XSVersion named: '1.0'
"
Class {
	#name : 'XSVersion10',
	#superclass : 'XSVersion',
	#category : 'XML-Schema-Schema',
	#package : 'XML-Schema',
	#tag : 'Schema'
}

{ #category : 'accessing' }
XSVersion10 >> builderClass [

	^ XSSchemaBuilder
]

{ #category : 'accessing' }
XSVersion10 >> builtInAttributes [

	^ XSBuiltInAttributes
]

{ #category : 'accessing' }
XSVersion10 >> builtInTypes [

	^ XSBuiltInTypes
]

{ #category : 'accessing' }
XSVersion10 >> elementAssessmentClass [

	^ XSElementAssessment
]

{ #category : 'accessing' }
XSVersion10 >> grammar [

	^ XSSchemaGrammar default
]

{ #category : 'accessing' }
XSVersion10 >> name [

	^ '1.0'
]

{ #category : 'accessing' }
XSVersion10 >> regexClass [

	^ XSRegex
]
