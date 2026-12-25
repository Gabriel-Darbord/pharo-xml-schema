"
I say what one kind of element in a schema document may have: attributes with their types, the names of the required ones, and the content model as an XSTerm. See XSSchemaGrammar.
"
Class {
	#name : 'XSGrammarDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'attributes',
		'required',
		'content'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSGrammarDefinition >> attributes [

	^ attributes
]

{ #category : 'accessing' }
XSGrammarDefinition >> attributes: anObject [

	attributes := anObject
]

{ #category : 'accessing' }
XSGrammarDefinition >> content [

	^ content
]

{ #category : 'accessing' }
XSGrammarDefinition >> content: anObject [

	content := anObject
]

{ #category : 'accessing' }
XSGrammarDefinition >> name [

	^ name
]

{ #category : 'accessing' }
XSGrammarDefinition >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
XSGrammarDefinition >> required [

	^ required
]

{ #category : 'accessing' }
XSGrammarDefinition >> required: anObject [

	required := anObject
]
