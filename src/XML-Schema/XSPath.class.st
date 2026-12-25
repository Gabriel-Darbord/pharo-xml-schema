"
I am an expression of the small part of XPath that selectors and fields may use. I am a list of alternatives, see XSPathBranch.

	(XSPath selector: './/person | staff/person' in: XSNamespaceContext new) branches size. ""2""
"
Class {
	#name : 'XSPath',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'branches'
	],
	#classInstVars : [
		'selectorSyntax',
		'fieldSyntax'
	],
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'instance creation' }
XSPath class >> field: aString in: aContext [
	"Read the expression of a field. In contrast to a selector it can end with an attribute."

	^ self new
		  read: aString
		  syntax: self fieldSyntax
		  rule: 'c-fields-xpaths'
		  in: aContext
]

{ #category : 'private' }
XSPath class >> fieldSyntax [

	^ fieldSyntax ifNil: [
			  fieldSyntax := self syntaxWithLast:
				                 (String streamContents: [ :stream |
					                  stream << self stepPattern << '|(@|attribute\s*::)\s*' << self nameTestPattern ]) ]
]

{ #category : 'private' }
XSPath class >> nameTestPattern [

	^ '(\*|[\i-[:]][\c-[:]]*(:(\*|[\i-[:]][\c-[:]]*))?)'
]

{ #category : 'class initialization' }
XSPath class >> reset [

	<script>
	selectorSyntax := fieldSyntax := nil
]

{ #category : 'instance creation' }
XSPath class >> selector: aString in: aContext [
	"Read the expression of a selector. aContext tells the namespaces of prefixes. Signal XSInvalidValue when it is not in the part of XPath that the standard allows."

	^ self new
		  read: aString
		  syntax: self selectorSyntax
		  rule: 'c-selector-xpath'
		  in: aContext
]

{ #category : 'private' }
XSPath class >> selectorSyntax [

	^ selectorSyntax ifNil: [ selectorSyntax := self syntaxWithLast: self stepPattern ]
]

{ #category : 'private' }
XSPath class >> stepPattern [

	^ String streamContents: [ :stream | stream << '(\.|(child\s*::\s*)?' << self nameTestPattern << ')' ]
]

{ #category : 'private' }
XSPath class >> syntaxWithLast: aString [
	"Answer the pattern for one alternative of a path whose last step matches the pattern aString."

	^ XSRegex on:
		  (String streamContents: [ :stream | stream << '\s*(\.\s*//\s*)?(' << self stepPattern << '\s*/\s*)*(' << aString << ')\s*' ])
]

{ #category : 'accessing' }
XSPath >> branches [

	^ branches
]

{ #category : 'accessing' }
XSPath >> expression [

	^ expression
]

{ #category : 'testing' }
XSPath >> matches: aCollection [
	"Answer whether I lead from an element down to a descendant. aCollection has the names of the elements on the way, without the one where I start."

	^ branches anySatisfy: [ :each | each attribute isNil and: [ each matches: aCollection ] ]
]

{ #category : 'printing' }
XSPath >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: expression;
		nextPut: $)
]

{ #category : 'initialization' }
XSPath >> read: aString syntax: aRegex rule: aRule in: aContext [

	expression := aString.
	branches := (aString splitOn: $|) collect: [ :each |
			            (aRegex matches: each) ifFalse: [
					            XSInvalidValue
						            signalRule: aRule
						            because: ('The path {1} is not in the part of XPath that is allowed here' format: { aString printString }) ].
			            XSPathBranch from: (each reject: [ :character | character isSeparator ]) in: aContext rule: aRule ]
]
