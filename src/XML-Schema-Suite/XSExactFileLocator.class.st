"
I find a file only when its name is written in the same small and capital letters. So the suite of the W3C gives the same answers on every file system.
"
Class {
	#name : 'XSExactFileLocator',
	#superclass : 'XSFileLocator',
	#instVars : [
		'names'
	],
	#category : 'XML-Schema-Suite-Running',
	#package : 'XML-Schema-Suite',
	#tag : 'Running'
}

{ #category : 'locating' }
XSExactFileLocator >> contentsAt: aString namespace: aNamespace [

	| file |
	file := (XSUri from: aString) asFileReference ifNil: [ ^ nil ].
	^ (self namesIn: file parent) ifNotNil: [ :found |
		  (found includes: file basename) ifTrue: [ super contentsAt: aString namespace: aNamespace ] ]
]

{ #category : 'initialization' }
XSExactFileLocator >> initialize [

	super initialize.
	names := Dictionary new
]

{ #category : 'private' }
XSExactFileLocator >> namesIn: aDirectory [

	^ names
		  at: aDirectory pathString
		  ifAbsentPut: [ aDirectory exists ifTrue: [ aDirectory children collect: [ :each | each basename ] as: Set ] ]
]
