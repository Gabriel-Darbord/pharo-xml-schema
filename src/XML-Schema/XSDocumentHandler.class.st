"
I pass the elements that the parser reads on to an XSValidator.
"
Class {
	#name : 'XSDocumentHandler',
	#superclass : 'XSContentHandler',
	#instVars : [
		'validator'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'handling - content' }
XSDocumentHandler >> endElement: anXSName [

	validator endElement
]

{ #category : 'handling - declaration' }
XSDocumentHandler >> generalEntityDeclaration: aName publicID: aPublicID systemID: aSystemID ndata: aNotation [

	aNotation isEmptyOrNil ifFalse: [ validator addEntity: aName ]
]

{ #category : 'accessing' }
XSDocumentHandler >> readingColumn [

	^ tokenizer ifNil: [ 1 ] ifNotNil: [ tokenizer column ]
]

{ #category : 'accessing' }
XSDocumentHandler >> readingLine [
	"The line where the parser is now."

	^ tokenizer ifNil: [ 1 ] ifNotNil: [ tokenizer line ]
]

{ #category : 'handling - content' }
XSDocumentHandler >> startElement: anXSName attributes: anArray [

	validator
		startElement: anXSName
		attributes: anArray
		context: context
		line: self line
		column: self column
]

{ #category : 'handling' }
XSDocumentHandler >> text: aString [

	validator text: aString
]

{ #category : 'accessing' }
XSDocumentHandler >> validator: aValidator [

	validator := aValidator
]
