"
I find documents in a dictionary, by their location, or by their namespace when no location is found.

	XSMemoryLocator new
		at: 'types.xsd' put: '<xs:schema xmlns:xs=""http://www.w3.org/2001/XMLSchema""/>';
		yourself
"
Class {
	#name : 'XSMemoryLocator',
	#superclass : 'XSLocator',
	#instVars : [
		'contents'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSMemoryLocator >> at: aLocationOrNamespace put: aStringOrBytes [

	^ contents at: aLocationOrNamespace put: aStringOrBytes
]

{ #category : 'locating' }
XSMemoryLocator >> contentsAt: aString namespace: aNamespace [

	^ contents at: aString ifAbsent: [ contents at: aNamespace ifAbsent: [ nil ] ]
]

{ #category : 'initialization' }
XSMemoryLocator >> initialize [

	super initialize.
	contents := Dictionary new
]

{ #category : 'locating' }
XSMemoryLocator >> locationFor: aNamespace [

	^ (contents includesKey: aNamespace) ifTrue: [ aNamespace ]
]
