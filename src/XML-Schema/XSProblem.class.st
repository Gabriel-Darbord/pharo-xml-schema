"
I am one error in a schema or in a document: the rule of the standard that is broken, a sentence with the reason, and the place.

The rule is the name that the standard gives, with the number of the clause where there is one, such as cvc-complex-type.2.4. The place is a line and a column when the document was read from text, and the path of the element.
"
Class {
	#name : 'XSProblem',
	#superclass : 'Object',
	#instVars : [
		'rule',
		'reason',
		'uri',
		'line',
		'column',
		'path'
	],
	#category : 'XML-Schema-Errors',
	#package : 'XML-Schema',
	#tag : 'Errors'
}

{ #category : 'instance creation' }
XSProblem class >> rule: aString reason: anotherString [

	^ self new
		  rule: aString;
		  reason: anotherString;
		  yourself
]

{ #category : 'instance creation' }
XSProblem class >> rule: aString reason: anotherString node: aNode [
	"Answer a problem at the place of an element of a schema document."

	^ (self rule: aString reason: anotherString)
		  line: aNode line;
		  column: aNode column;
		  uri: (aNode document ifNotNil: [ :document | document uri ]);
		  yourself
]

{ #category : 'converting' }
XSProblem >> asString [
	"Answer a line for people: the place, the rule and the reason."

	^ String streamContents: [ :stream |
			  uri ifNotNil: [
					  stream
						  nextPutAll: uri;
						  nextPut: $: ].
			  line ifNotNil: [
					  stream
						  print: line;
						  nextPut: $:;
						  print: column;
						  nextPut: $: ].
			  uri isNil & line isNil ifFalse: [ stream space ].
			  stream
				  nextPutAll: rule;
				  nextPutAll: ': ';
				  nextPutAll: reason.
			  path ifNotNil: [
					  stream
						  nextPutAll: ' at ';
						  nextPutAll: path ] ]
]

{ #category : 'accessing' }
XSProblem >> column [

	^ column
]

{ #category : 'accessing' }
XSProblem >> column: anObject [

	column := anObject
]

{ #category : 'accessing' }
XSProblem >> line [

	^ line
]

{ #category : 'accessing' }
XSProblem >> line: anObject [

	line := anObject
]

{ #category : 'accessing' }
XSProblem >> path [

	^ path
]

{ #category : 'accessing' }
XSProblem >> path: anObject [

	path := anObject
]

{ #category : 'printing' }
XSProblem >> printOn: aStream [

	aStream nextPutAll: self asString
]

{ #category : 'accessing' }
XSProblem >> reason [

	^ reason
]

{ #category : 'accessing' }
XSProblem >> reason: anObject [

	reason := anObject
]

{ #category : 'accessing' }
XSProblem >> rule [

	^ rule
]

{ #category : 'accessing' }
XSProblem >> rule: anObject [

	rule := anObject
]

{ #category : 'accessing' }
XSProblem >> uri [

	^ uri
]

{ #category : 'accessing' }
XSProblem >> uri: anObject [

	uri := anObject
]
