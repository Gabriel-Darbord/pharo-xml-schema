"
I am XML Schema 1.1, https://www.w3.org/TR/xmlschema11-1/ and https://www.w3.org/TR/xmlschema11-2/.
	XSVersion named: '1.1'
"
Class {
	#name : 'XSVersion11',
	#superclass : 'XSVersion',
	#category : 'XML-Schema-Schema',
	#package : 'XML-Schema',
	#tag : 'Schema'
}

{ #category : 'testing' }
XSVersion11 >> allowsLateHints [

	^ true
]

{ #category : 'accessing' }
XSVersion11 >> builderClass [

	^ XSSchemaBuilder11
]

{ #category : 'accessing' }
XSVersion11 >> builtInAttributes [

	^ XSBuiltInAttributes11
]

{ #category : 'accessing' }
XSVersion11 >> builtInTypes [

	^ XSBuiltInTypes11
]

{ #category : 'accessing' }
XSVersion11 >> elementAssessmentClass [

	^ XSElementAssessment11
]

{ #category : 'values' }
XSVersion11 >> fieldValueOf: aSimpleValue [
	"In this version a list with one value is equal to that value."

	| atoms |
	atoms := OrderedCollection new.
	aSimpleValue atomsDo: [ :each | atoms add: each ].
	^ atoms size = 1
		  ifTrue: [ atoms first ]
		  ifFalse: [ aSimpleValue ]
]

{ #category : 'accessing' }
XSVersion11 >> grammar [

	^ XSSchemaGrammar11 default
]

{ #category : 'accessing' }
XSVersion11 >> name [

	^ '1.1'
]

{ #category : 'reading' }
XSVersion11 >> prepare: aNode ifInvalid: aBlock [

	XSConditionalInclusion new applyTo: aNode ifInvalid: aBlock
]

{ #category : 'accessing' }
XSVersion11 >> regexClass [

	^ XSRegex11
]
