"
I ask several locators one after the other. The first that has the document answers it.

	XSFileLocator new , XSNetworkLocator new
"
Class {
	#name : 'XSLocatorChain',
	#superclass : 'XSLocator',
	#instVars : [
		'locators'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
XSLocatorChain class >> of: aCollection [

	^ self new setLocators: aCollection
]

{ #category : 'locating' }
XSLocatorChain >> contentsAt: aString namespace: aNamespace [

	locators do: [ :each | (each contentsAt: aString namespace: aNamespace) ifNotNil: [ :contents | ^ contents ] ].
	^ nil
]

{ #category : 'operations' }
XSLocatorChain >> forFilesIn: aFileSystem [

	^ self class of: (locators collect: [ :each | each forFilesIn: aFileSystem ])
]

{ #category : 'locating' }
XSLocatorChain >> locationFor: aNamespace [

	locators do: [ :each | (each locationFor: aNamespace) ifNotNil: [ :location | ^ location ] ].
	^ nil
]

{ #category : 'initialization' }
XSLocatorChain >> setLocators: aCollection [

	locators := aCollection
]
