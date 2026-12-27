"
I am an attribute in the tree that an assertion sees. I have the type of my declaration, or no type when the attribute was not validated. The type of my value can be another one: that of a member, when my type is a union.
"
Class {
	#name : 'XSDataAttribute',
	#superclass : 'XSDataNode',
	#instVars : [
		'string',
		'value',
		'isStringHidden'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSDataAttribute class >> name: anXSName string: aString value: aSimpleValue [

	^ self new setName: anXSName string: aString value: aSimpleValue
]

{ #category : 'building' }
XSDataAttribute >> beUncheckedFor: aString [

	super beUncheckedFor: aString.
	self hideString
]

{ #category : 'axes' }
XSDataAttribute >> followingDo: aBlock [
	"The content of my element comes after me."

	parent ifNotNil: [
			parent descendantsDo: aBlock.
			parent followingDo: aBlock ]
]

{ #category : 'axes' }
XSDataAttribute >> followingSiblingsDo: aBlock [
	"An attribute has no siblings."

	
]

{ #category : 'building' }
XSDataAttribute >> hideString [
	"Nobody knows what the type does with the white space in me, as long as my value is not known."

	isStringHidden := true
]

{ #category : 'initialization' }
XSDataAttribute >> initialize [

	super initialize.
	isStringHidden := false
]

{ #category : 'accessing' }
XSDataAttribute >> kind [

	^ 'attribute'
]

{ #category : 'axes' }
XSDataAttribute >> precedingDo: aBlock [

	parent ifNotNil: [ parent precedingDo: aBlock ]
]

{ #category : 'axes' }
XSDataAttribute >> precedingSiblingsDo: aBlock [
	"An attribute has no siblings."

	
]

{ #category : 'accessing' }
XSDataAttribute >> prefix [

	^ parent ifNotNil: [ parent prefixOf: name namespace allowsEmpty: false ]
]

{ #category : 'private' }
XSDataAttribute >> setName: anXSName string: aString value: aSimpleValue [

	name := anXSName.
	string := aString.
	value := aSimpleValue.
	type := aSimpleValue ifNotNil: [ aSimpleValue type ]
]

{ #category : 'accessing' }
XSDataAttribute >> string [

	isStringHidden ifTrue: [ self checkKnown ].
	^ string
]

{ #category : 'accessing' }
XSDataAttribute >> stringSize [
	"The number of characters in me, also when my string is hidden."

	^ string size
]

{ #category : 'accessing' }
XSDataAttribute >> typedAtoms [

	self checkKnown.
	^ value ifNil: [ { (XSSimpleValue untyped: string) } ] ifNotNil: [ value atoms ]
]
