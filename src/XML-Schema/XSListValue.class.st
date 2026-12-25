"
I am a value of a list type. My items are typed values, and my value is the array of their values.
"
Class {
	#name : 'XSListValue',
	#superclass : 'XSSimpleValue',
	#instVars : [
		'items'
	],
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'instance creation' }
XSListValue class >> type: aListType items: anArray lexical: aString [

	^ (self type: aListType value: (anArray collect: [ :each | each value ]) lexical: aString) setItems: anArray
]

{ #category : 'comparing' }
XSListValue >> = anObject [

	self == anObject ifTrue: [ ^ true ].
	^ self class = anObject class and: [ items = anObject items ]
]

{ #category : 'enumerating' }
XSListValue >> atomsDo: aBlock [

	items do: [ :each | each atomsDo: aBlock ]
]

{ #category : 'comparing' }
XSListValue >> compare: aSimpleValue [

	^ nil
]

{ #category : 'comparing' }
XSListValue >> hash [

	^ items hash
]

{ #category : 'accessing' }
XSListValue >> items [
	"My items as typed values."

	^ items
]

{ #category : 'initialization' }
XSListValue >> setItems: anArray [

	items := anArray
]

{ #category : 'accessing' }
XSListValue >> size [

	^ items size
]
