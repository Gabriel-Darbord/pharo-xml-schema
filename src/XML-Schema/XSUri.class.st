"
I am a reference to a resource, as RFC 3986 defines it. I resolve the location of a schema against the document that names it.

	XSUri resolve: '../common/types.xsd' against: 'file:///schemas/order/order.xsd'. ""'file:///schemas/common/types.xsd'""

I change no character, since the names of files can have characters that a strict URI has not.
"
Class {
	#name : 'XSUri',
	#superclass : 'Object',
	#instVars : [
		'scheme',
		'authority',
		'path',
		'query',
		'fragment'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'instance creation' }
XSUri class >> forFile: aFileReference [
	"Answer the address of a file, such as file:///schemas/order.xsd."

	| path |
	path := aFileReference asFileReference asAbsolute canonicalize pathString copyReplaceAll: '\' with: '/'.
	path := String streamContents: [ :stream |
			        (path beginsWith: '/') ifFalse: [ stream nextPut: $/ ].
			        path do: [ :each |
					        ('%#? ' includes: each)
						        ifTrue: [
								        stream
									        nextPut: $%;
									        nextPutAll: (each asInteger printStringHex padLeftTo: 2 with: $0) ]
						        ifFalse: [ stream nextPut: each ] ] ].
	^ self new
		  scheme: 'file';
		  authority: '';
		  path: path;
		  yourself
]

{ #category : 'instance creation' }
XSUri class >> from: aString [

	^ self new read: aString trimBoth
]

{ #category : 'operations' }
XSUri class >> resolve: aString against: aBase [
	"Answer the address that the reference aString has in a document with the address aBase, as a string. Without a base the reference stays as it is."

	aBase isEmptyOrNil ifTrue: [ ^ (self from: aString) asString ].
	^ ((self from: aString) resolvedAgainst: (self from: aBase)) asString
]

{ #category : 'converting' }
XSUri >> asFileReference [
	"Answer the file that I name, or nil when I am no address of a file."

	(scheme isNil or: [ scheme = 'file' ]) ifFalse: [ ^ nil ].
	^ [ ((path copyReplaceAll: '+' with: '%2B') urlDecoded) asFileReference ]
		  on: ZnCharacterEncodingError
		  do: [ path asFileReference ]
]

{ #category : 'converting' }
XSUri >> asString [

	^ String streamContents: [ :stream |
			  scheme ifNotNil: [
					  stream
						  nextPutAll: scheme;
						  nextPut: $: ].
			  authority ifNotNil: [
					  stream
						  nextPutAll: '//';
						  nextPutAll: authority ].
			  stream nextPutAll: path.
			  query ifNotNil: [
					  stream
						  nextPut: $?;
						  nextPutAll: query ].
			  fragment ifNotNil: [
					  stream
						  nextPut: $#;
						  nextPutAll: fragment ] ]
]

{ #category : 'accessing' }
XSUri >> authority [

	^ authority
]

{ #category : 'accessing' }
XSUri >> authority: anObject [

	authority := anObject
]

{ #category : 'accessing' }
XSUri >> directory [
	"My path up to the last slash."

	path isEmpty & authority isNotNil ifTrue: [ ^ '/' ].
	^ path first: (path lastIndexOf: $/)
]

{ #category : 'private' }
XSUri >> endOfSchemeIn: aString [
	"Answer the index of the colon after a scheme, or 0."

	| index |
	index := aString indexOf: $:.
	index > 1 ifFalse: [ ^ 0 ].
	aString first isLetter ifFalse: [ ^ 0 ].
	2 to: index - 1 do: [ :each |
			| character |
			character := aString at: each.
			(character isAlphaNumeric or: [ '+-.' includes: character ]) ifFalse: [ ^ 0 ] ].
	^ index
]

{ #category : 'accessing' }
XSUri >> fragment [

	^ fragment
]

{ #category : 'accessing' }
XSUri >> fragment: anObject [

	fragment := anObject
]

{ #category : 'accessing' }
XSUri >> path [

	^ path
]

{ #category : 'accessing' }
XSUri >> path: anObject [

	path := anObject
]

{ #category : 'printing' }
XSUri >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: self asString;
		nextPut: $)
]

{ #category : 'accessing' }
XSUri >> query [

	^ query
]

{ #category : 'accessing' }
XSUri >> query: anObject [

	query := anObject
]

{ #category : 'initialization' }
XSUri >> read: aString [
	"Take aString apart as the appendix B of RFC 3986 does."

	| rest index |
	rest := aString.
	index := rest indexOf: $#.
	index > 0 ifTrue: [
			fragment := rest allButFirst: index.
			rest := rest first: index - 1 ].
	index := rest indexOf: $?.
	index > 0 ifTrue: [
			query := rest allButFirst: index.
			rest := rest first: index - 1 ].
	index := self endOfSchemeIn: rest.
	index > 0 ifTrue: [
			scheme := (rest first: index - 1) asLowercase.
			rest := rest allButFirst: index ].
	(rest beginsWith: '//') ifTrue: [
			index := rest indexOf: $/ startingAt: 3.
			index = 0 ifTrue: [ index := rest size + 1 ].
			authority := rest copyFrom: 3 to: index - 1.
			rest := rest copyFrom: index to: rest size ].
	path := rest
]

{ #category : 'operations' }
XSUri >> resolvedAgainst: aBase [
	"Follow the section 5.2.2 of RFC 3986."

	| result |
	scheme ifNotNil: [
			^ self copy
				  path: (self withoutDots: path);
				  yourself ].
	result := aBase copy
		          fragment: fragment;
		          query: query;
		          yourself.
	authority ifNotNil: [
			^ result
				  authority: authority;
				  path: (self withoutDots: path);
				  yourself ].
	path ifEmpty: [
			^ result
				  query: (query ifNil: [ aBase query ]);
				  yourself ].
	^ result
		  path: (self withoutDots: ((path beginsWith: '/')
						    ifTrue: [ path ]
						    ifFalse: [ aBase directory , path ]));
		  yourself
]

{ #category : 'accessing' }
XSUri >> scheme [

	^ scheme
]

{ #category : 'accessing' }
XSUri >> scheme: anObject [

	scheme := anObject
]

{ #category : 'private' }
XSUri >> withoutDots: aString [
	"Answer the path without the segments . and .. inside it. A path never leads above its root."

	| segments result |
	segments := aString splitOn: $/.
	result := OrderedCollection new.
	segments do: [ :each |
			each = '..' ifTrue: [
					(result isEmpty or: [ result last = '..' ])
						ifTrue: [ result add: each ]
						ifFalse: [ (result size = 1 and: [ result first isEmpty ]) ifFalse: [ result removeLast ] ] ].
			(#( '.' '..' ) includes: each) ifFalse: [ result add: each ] ].
	(#( '.' '..' ) includes: segments last) ifTrue: [ result add: '' ].
	^ result joinUsing: '/'
]
