"
I am what an expression sees while it is evaluated: the current item with its position, and the variables. A path and a predicate evaluate their parts with a new focus for each item.
"
Class {
	#name : 'XSFocus',
	#superclass : 'Object',
	#instVars : [
		'item',
		'position',
		'size',
		'variables',
		'evaluation'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSFocus class >> on: anItem variables: aDictionary evaluation: anEvaluation [

	^ self new setItem: anItem variables: aDictionary evaluation: anEvaluation
]

{ #category : 'accessing' }
XSFocus >> at: anItem [

	^ self at: anItem position: 1 size: 1
]

{ #category : 'evaluating' }
XSFocus >> at: anItem position: anInteger size: anotherInteger [

	^ self copy
		  setItem: anItem position: anInteger size: anotherInteger;
		  yourself
]

{ #category : 'evaluating' }
XSFocus >> bind: aString to: aCollection [

	^ self copy
		  setVariables: (variables copy
				   at: aString put: aCollection;
				   yourself);
		  yourself
]

{ #category : 'evaluating' }
XSFocus >> charge: anInteger [

	evaluation charge: anInteger
]

{ #category : 'private' }
XSFocus >> checkItem [
	"The assertion of a simple type has no current item, it only has a variable."

	item ifNil: [ XSExpressionError signal: 'XPDY0002' because: 'There is no current item here' ]
]

{ #category : 'accessing' }
XSFocus >> evaluation [

	^ evaluation
]

{ #category : 'accessing' }
XSFocus >> item [

	self checkItem.
	^ item
]

{ #category : 'accessing' }
XSFocus >> position [

	self checkItem.
	^ position
]

{ #category : 'private' }
XSFocus >> setItem: anItem position: anInteger size: anotherInteger [

	item := anItem.
	position := anInteger.
	size := anotherInteger
]

{ #category : 'private' }
XSFocus >> setItem: anItem variables: aDictionary evaluation: anEvaluation [

	item := anItem.
	position := 1.
	size := 1.
	variables := aDictionary.
	evaluation := anEvaluation
]

{ #category : 'private' }
XSFocus >> setVariables: aDictionary [

	variables := aDictionary
]

{ #category : 'accessing' }
XSFocus >> size [

	self checkItem.
	^ size
]

{ #category : 'accessing' }
XSFocus >> valueOf: aString [

	^ variables at: aString
]
