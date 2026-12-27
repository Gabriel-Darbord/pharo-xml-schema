"
I know the attributes of the namespaces of xsi and xml, with the types of XML Schema 1.1.
"
Class {
	#name : 'XSBuiltInAttributes11',
	#superclass : 'XSBuiltInAttributes',
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'private' }
XSBuiltInAttributes11 class >> builtInTypes [

	^ XSBuiltInTypes11
]

{ #category : 'private' }
XSBuiltInAttributes11 class >> regexClass [

	^ XSRegex11
]
