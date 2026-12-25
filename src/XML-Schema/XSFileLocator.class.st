"
I find documents in a file system. With a root I refuse every file outside of this directory.

	XSFileLocator new.
	XSFileLocator root: 'schemas' asFileReference.
"
Class {
	#name : 'XSFileLocator',
	#superclass : 'XSLocator',
	#instVars : [
		'root'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
XSFileLocator class >> root: aFileReference [

	^ self new
		  root: aFileReference;
		  yourself
]

{ #category : 'locating' }
XSFileLocator >> contentsAt: aString namespace: aNamespace [

	| file |
	file := (XSUri from: aString) asFileReference ifNil: [ ^ nil ].
	root ifNotNil: [
			file := (root resolve: file) canonicalize.
			(root contains: file) ifFalse: [ ^ nil ] ].
	^ file isFile ifTrue: [ file binaryReadStreamDo: [ :stream | stream upToEnd ] ]
]

{ #category : 'accessing' }
XSFileLocator >> root [
	"The directory that I do not leave, or nil."

	^ root
]

{ #category : 'accessing' }
XSFileLocator >> root: aFileReference [

	root := aFileReference asFileReference asAbsolute canonicalize
]
