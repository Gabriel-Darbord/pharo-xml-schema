"
I find documents in a file system: on the disk, or in the one of my root. With a root I refuse every file outside of this directory.

	XSFileLocator new.
	XSFileLocator root: 'schemas' asFileReference.
"
Class {
	#name : 'XSFileLocator',
	#superclass : 'XSLocator',
	#instVars : [
		'root',
		'fileSystem'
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
	file := (XSUri from: aString) asFileReferenceIn: self fileSystem.
	file ifNil: [ ^ nil ].
	root ifNotNil: [
			file := (root resolve: file) canonicalize.
			(root contains: file) ifFalse: [ ^ nil ] ].
	^ file isFile ifTrue: [ file binaryReadStreamDo: [ :stream | stream upToEnd ] ]
]

{ #category : 'accessing' }
XSFileLocator >> fileSystem [
	"The file system that I look in."

	^ fileSystem ifNil: [ FileSystem disk ]
]

{ #category : 'accessing' }
XSFileLocator >> fileSystem: aFileSystem [

	fileSystem := aFileSystem
]

{ #category : 'operations' }
XSFileLocator >> forFilesIn: aFileSystem [
	"With a root I find nothing in another file system, since all of it is outside of the root."

	self fileSystem = aFileSystem ifTrue: [ ^ self ].
	root ifNotNil: [ ^ XSLocator new ].
	^ self copy
		  fileSystem: aFileSystem;
		  yourself
]

{ #category : 'accessing' }
XSFileLocator >> root [
	"The directory that I do not leave, or nil."

	^ root
]

{ #category : 'accessing' }
XSFileLocator >> root: aFileReference [

	root := aFileReference asFileReference asAbsolute canonicalize.
	self fileSystem: root fileSystem
]
