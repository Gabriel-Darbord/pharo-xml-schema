"
I find the documents that a schema names with import, include and redefine. My subclasses say where they look.

A subclass answers in contentsAt:namespace: the bytes or the string of the document, or nil when it has none. It may map locations and namespaces as it likes. A program gives a locator to XSSchemaLoader. Nothing is fetched from the network, except with an XSNetworkLocator.
"
Class {
	#name : 'XSLocator',
	#superclass : 'Object',
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'operations' }
XSLocator >> , aLocator [
	"Answer a locator that asks me first and then aLocator."

	^ XSLocatorChain of: {
			  self.
			  aLocator }
]

{ #category : 'locating' }
XSLocator >> contentsAt: aString namespace: aNamespace [
	"Answer the bytes or the string of the document at the address aString, or nil when I have none. aNamespace is the one that the import or the document asks for, and can be nil. I myself find nothing."

	^ nil
]

{ #category : 'operations' }
XSLocator >> forFilesIn: aFileSystem [
	"Answer the locator that takes my place for files of aFileSystem. This is me, unless I look in a file system myself."

	^ self
]

{ #category : 'locating' }
XSLocator >> locationFor: aNamespace [
	"Answer an address for a namespace that is imported without a location, or nil."

	^ nil
]
