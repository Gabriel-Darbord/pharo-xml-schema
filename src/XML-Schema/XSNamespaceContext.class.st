"
I tell the namespace of each prefix at a place in a document. The types QName and NOTATION need me to find their value.

	XSNamespaceContext withAll: { 'xs' -> 'http://www.w3.org/2001/XMLSchema' } asDictionary

An unknown prefix has the namespace nil. The prefix of the default namespace is the empty string.
"
Class {
	#name : 'XSNamespaceContext',
	#superclass : 'Object',
	#instVars : [
		'namespaces',
		'elementNamespace'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSNamespaceContext class >> withAll: aDictionary [
	"Answer a context with the namespaces of aDictionary by their prefixes."

	^ self new setNamespaces: aDictionary
]

{ #category : 'accessing' }
XSNamespaceContext >> elementNamespace [
	"The namespace that names of elements without a prefix have in an XPath expression. This is none, unless a schema of version 1.1 says something else."

	^ elementNamespace ifNil: [ '' ]
]

{ #category : 'operations' }
XSNamespaceContext >> extendedWith: aDictionary [
	"Answer a context that also has the namespaces of aDictionary. They hide mine with the same prefix."

	^ self class withAll: (namespaces copy
			   addAll: aDictionary;
			   yourself)
]

{ #category : 'initialization' }
XSNamespaceContext >> initialize [

	super initialize.
	namespaces := Dictionary new
]

{ #category : 'accessing' }
XSNamespaceContext >> namespaceForPrefix: aString [
	"Answer the namespace of a prefix, or nil when the prefix is unknown. The empty prefix without a declaration has the empty namespace."

	aString = 'xml' ifTrue: [ ^ XSName xmlNamespace ].
	^ namespaces at: aString ifAbsent: [ aString ifEmpty: [ '' ] ifNotEmpty: [ nil ] ]
]

{ #category : 'accessing' }
XSNamespaceContext >> namespaces [

	^ namespaces
]

{ #category : 'accessing' }
XSNamespaceContext >> resolve: aString [
	"Answer the expanded name of a qualified name, or nil when its prefix is unknown."

	| index |
	index := aString indexOf: $:.
	^ (self namespaceForPrefix: (aString first: (index - 1 max: 0))) ifNotNil: [ :namespace |
		  XSName namespace: namespace localName: (aString allButFirst: index) ]
]

{ #category : 'private' }
XSNamespaceContext >> setElementNamespace: aString [

	elementNamespace := aString
]

{ #category : 'initialization' }
XSNamespaceContext >> setNamespaces: aDictionary [

	namespaces := aDictionary
]

{ #category : 'accessing' }
XSNamespaceContext >> withElementNamespace: aString [
	"Answer a copy of me for XPath expressions, see elementNamespace."

	^ self copy setElementNamespace: aString
]
