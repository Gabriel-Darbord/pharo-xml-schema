"
I am an expanded name: a namespace and a local name. The namespace is the empty string for a name that is in no namespace.

I am the value of the types QName and NOTATION, and the key by which a schema knows its components.

	XSName namespace: 'http://www.w3.org/2001/XMLSchema' localName: 'decimal'
"
Class {
	#name : 'XSName',
	#superclass : 'Object',
	#instVars : [
		'namespace',
		'localName',
		'hash'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSName class >> from: aStringOrName [
	"Answer the name written in Clark notation: {namespace}name, or name alone. A name answers itself."

	| end |
	aStringOrName class = self ifTrue: [ ^ aStringOrName ].
	(aStringOrName beginsWith: '{') ifFalse: [ ^ self localName: aStringOrName ].
	end := aStringOrName indexOf: $}.
	^ self namespace: (aStringOrName copyFrom: 2 to: end - 1) localName: (aStringOrName allButFirst: end)
]

{ #category : 'instance creation' }
XSName class >> instance: aString [
	"Answer a name of the namespace for the attributes xsi:type, xsi:nil and their like."

	^ self namespace: self instanceNamespace localName: aString
]

{ #category : 'accessing' }
XSName class >> instanceNamespace [

	^ 'http://www.w3.org/2001/XMLSchema-instance'
]

{ #category : 'instance creation' }
XSName class >> localName: aString [
	"Answer a name that is in no namespace."

	^ self namespace: '' localName: aString
]

{ #category : 'instance creation' }
XSName class >> namespace: aString localName: anotherString [

	^ self new setNamespace: aString localName: anotherString
]

{ #category : 'instance creation' }
XSName class >> schema: aString [
	"Answer a name of the namespace of XML Schema."

	^ self namespace: self schemaNamespace localName: aString
]

{ #category : 'accessing' }
XSName class >> schemaNamespace [

	^ 'http://www.w3.org/2001/XMLSchema'
]

{ #category : 'accessing' }
XSName class >> xmlNamespace [

	^ 'http://www.w3.org/XML/1998/namespace'
]

{ #category : 'comparing' }
XSName >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class == anObject class and: [ localName = anObject localName and: [ namespace = anObject namespace ] ]
]

{ #category : 'converting' }
XSName >> asString [
	"Answer my form in Clark notation: {namespace}name."

	^ self hasNamespace
		  ifTrue: [ String streamContents: [ :stream | stream << '{' << namespace << '}' << localName ] ]
		  ifFalse: [ localName ]
]

{ #category : 'testing' }
XSName >> hasNamespace [

	^ namespace isNotEmpty
]

{ #category : 'comparing' }
XSName >> hash [

	^ hash
]

{ #category : 'accessing' }
XSName >> localName [

	^ localName
]

{ #category : 'accessing' }
XSName >> namespace [
	"The empty string when I am in no namespace."

	^ namespace
]

{ #category : 'printing' }
XSName >> printOn: aStream [

	aStream nextPutAll: self asString
]

{ #category : 'initialization' }
XSName >> setNamespace: aString localName: anotherString [

	namespace := aString.
	localName := anotherString.
	hash := aString hash bitXor: anotherString hash hashMultiply
]
