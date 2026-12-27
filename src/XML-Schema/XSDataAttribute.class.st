"
I am an attribute in the tree that an assertion sees. My value has the type that validation found, or no type when the attribute was not validated.
"
Class {
	#name : 'XSDataAttribute',
	#superclass : 'XSDataNode',
	#instVars : [
		'string',
		'value'
	],
	#category : 'XML-Schema-Expressions',
	#package : 'XML-Schema',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
XSDataAttribute class >> name: anXSName string: aString value: aSimpleValue [

	^ self new setName: anXSName string: aString value: aSimpleValue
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

	^ string
]

{ #category : 'accessing' }
XSDataAttribute >> typedAtoms [

	^ value ifNil: [ { (XSSimpleValue untyped: string) } ] ifNotNil: [ value atoms ]
]
