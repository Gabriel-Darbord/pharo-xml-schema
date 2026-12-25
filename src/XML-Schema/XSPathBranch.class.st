"
I am one alternative of an XSPath: some steps down to child elements, and perhaps an attribute at the end. When I am deep I began with .// and can start at every descendant.
"
Class {
	#name : 'XSPathBranch',
	#superclass : 'Object',
	#instVars : [
		'isDeep',
		'steps',
		'attribute'
	],
	#category : 'XML-Schema-Identity',
	#package : 'XML-Schema',
	#tag : 'Identity'
}

{ #category : 'instance creation' }
XSPathBranch class >> from: aString in: aContext rule: aRule [
	"Read aString, whose syntax is checked and which has no spaces."

	| branch path attribute |
	branch := self new.
	path := aString.
	(path beginsWith: './/') ifTrue: [
			branch isDeep: true.
			path := path allButFirst: 3 ].
	branch steps: (Array streamContents: [ :stream |
				 (path splitOn: $/) do: [ :step |
						 attribute := (step beginsWith: '@')
							              ifTrue: [ step allButFirst ]
							              ifFalse: [ (step beginsWith: 'attribute::') ifTrue: [ step allButFirst: 11 ] ].
						 attribute
							 ifNotNil: [
									 branch attribute: (XSNameTest
											  from: attribute
											  in: aContext
											  rule: aRule) ]
							 ifNil: [
									 step = '.' ifFalse: [
											 stream nextPut: (XSNameTest
													  from: (step withoutPrefix: 'child::')
													  in: aContext
													  rule: aRule) ] ] ] ]).
	^ branch
]

{ #category : 'accessing' }
XSPathBranch >> attribute [

	^ attribute
]

{ #category : 'accessing' }
XSPathBranch >> attribute: anObject [

	attribute := anObject
]

{ #category : 'initialization' }
XSPathBranch >> initialize [

	super initialize.
	isDeep := false.
	steps := #(  )
]

{ #category : 'accessing' }
XSPathBranch >> isDeep [

	^ isDeep
]

{ #category : 'accessing' }
XSPathBranch >> isDeep: anObject [

	isDeep := anObject
]

{ #category : 'testing' }
XSPathBranch >> matches: aCollection [
	"Answer whether my steps lead along the names of aCollection, up to its last one."

	^ self matches: aCollection after: 0
]

{ #category : 'testing' }
XSPathBranch >> matches: aCollection after: anInteger [
	"Answer whether my steps lead along the names of aCollection, up to its last one. The first names do not count, as many as anInteger says."

	| offset |
	offset := aCollection size - steps size.
	(offset = anInteger or: [ isDeep and: [ offset > anInteger ] ]) ifFalse: [ ^ false ].
	steps withIndexDo: [ :each :index | (each matches: (aCollection at: offset + index)) ifFalse: [ ^ false ] ].
	^ true
]

{ #category : 'accessing' }
XSPathBranch >> steps [

	^ steps
]

{ #category : 'accessing' }
XSPathBranch >> steps: anObject [

	steps := anObject
]
