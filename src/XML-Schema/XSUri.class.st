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
						        ifTrue: [ self putByte: each asInteger on: stream ]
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

{ #category : 'private' }
XSUri class >> putByte: aByte on: aStream [
	"Write a byte in the form %20."

	aStream nextPut: $%.
	aStream nextPutAll: (aByte printStringHex padLeftTo: 2 with: $0)
]

{ #category : 'operations' }
XSUri class >> resolve: aString against: aBase [
	"Answer the address that the reference aString has in a document with the address aBase, as a string. Without a base the reference stays as it is."

	aBase isEmptyOrNil ifTrue: [ ^ (self from: aString) asString ].
	^ ((self from: aString) resolvedAgainst: (self from: aBase)) asString
]

{ #category : 'converting' }
XSUri >> asFileReference [
	"Answer the file on the disk that I name, or nil when I am no address of a file."

	^ self asFileReferenceIn: FileSystem disk
]

{ #category : 'converting' }
XSUri >> asFileReferenceIn: aFileSystem [
	"Answer the file of aFileSystem that I name, or nil when I am no address of a file."

	(scheme isNil or: [ scheme = 'file' ]) ifFalse: [ ^ nil ].
	^ aFileSystem referenceTo: (self decode: path)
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

{ #category : 'private' }
XSUri >> decode: aString [
	"Answer aString with the characters that a form such as %20 stands for. An address can also have characters that a strict URI has not. When the bytes mean no character, answer aString itself."

	| bytes |
	bytes := ByteArray streamContents: [ :stream |
			         self
				         read: aString
				         charactersDo: [ :character | stream nextPutAll: character asString utf8Encoded ]
				         bytesDo: [ :byte | stream nextPut: byte ] ].
	^ [ bytes utf8Decoded ]
		  on: ZnCharacterEncodingError
		  do: [ aString ]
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

{ #category : 'testing' }
XSUri >> isUnreserved: aCharacter [
	"Answer whether aCharacter never has a meaning in a URI, so that it needs no form with %."

	^ aCharacter asInteger < 128 and: [ aCharacter isAlphaNumeric or: [ '-._~' includes: aCharacter ] ]
]

{ #category : 'private' }
XSUri >> nextByteFrom: aStream [
	"Answer the byte that the two digits after a % stand for. Answer nil, and read nothing, when they are no digits."

	| position digits |
	position := aStream position.
	digits := (aStream next: 2) asArray collect: [ :each | '0123456789abcdef' indexOf: each asLowercase ].
	(digits size = 2 and: [ digits allSatisfy: [ :each | each > 0 ] ]) ifTrue: [ ^ 16 * (digits first - 1) + digits second - 1 ].
	aStream position: position.
	^ nil
]

{ #category : 'private' }
XSUri >> normalize: aString [

	^ String streamContents: [ :stream |
			  self read: aString charactersDo: [ :character | self put: character on: stream ] bytesDo: [ :byte |
					  (self isUnreserved: byte asCharacter)
						  ifTrue: [ stream nextPut: byte asCharacter ]
						  ifFalse: [ self putByte: byte on: stream ] ] ]
]

{ #category : 'converting' }
XSUri >> normalized [
	"Answer me in the form that all addresses of the same document have, as far as RFC 3986 tells it in the section 6.2.2. A character that cannot stand in a strict URI gets the form %20, and one that can always stand there loses it."

	^ self copy
		  authority: (authority ifNil: [ scheme = 'file' ifTrue: [ '' ] ] ifNotNil: [ self normalizedAuthority ]);
		  path: (self normalize: path);
		  query: (query ifNotNil: [ self normalize: query ]);
		  fragment: (fragment ifNotNil: [ self normalize: fragment ]);
		  yourself
]

{ #category : 'private' }
XSUri >> normalizedAuthority [
	"The case of letters means nothing in the name of a host, but it does in the name and password of a user before it."

	| normal index |
	normal := self normalize: authority.
	index := normal lastIndexOf: $@.
	^ (normal first: index) , (normal allButFirst: index) asLowercase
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

{ #category : 'private' }
XSUri >> put: aCharacter on: aStream [
	"Write a character as it is when it can stand in a strict URI, and else its bytes in UTF-8."

	((self isUnreserved: aCharacter) or: [ ':/?#[]@!$&''()*+,;=' includes: aCharacter ])
		ifTrue: [ aStream nextPut: aCharacter ]
		ifFalse: [ aCharacter asString utf8Encoded do: [ :each | self putByte: each on: aStream ] ]
]

{ #category : 'private' }
XSUri >> putByte: aByte on: aStream [

	self class putByte: aByte on: aStream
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

{ #category : 'private' }
XSUri >> read: aString charactersDo: aBlock bytesDo: aByteBlock [
	"Evaluate aByteBlock with the byte of each form such as %20, and aBlock with each other character. A % without two digits is a character."

	| input |
	input := aString readStream.
	[ input atEnd ] whileFalse: [
			| character byte |
			character := input next.
			byte := character = $% ifTrue: [ self nextByteFrom: input ].
			byte ifNil: [ aBlock value: character ] ifNotNil: [ aByteBlock value: byte ] ]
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
