"
I declare a notation. The type NOTATION takes its values from the names of my instances.
"
Class {
	#name : 'XSNotation',
	#superclass : 'Object',
	#instVars : [
		'name',
		'publicId',
		'systemId'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSNotation >> name [

	^ name
]

{ #category : 'accessing' }
XSNotation >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
XSNotation >> publicId [

	^ publicId
]

{ #category : 'accessing' }
XSNotation >> publicId: anObject [

	publicId := anObject
]

{ #category : 'accessing' }
XSNotation >> systemId [

	^ systemId
]

{ #category : 'accessing' }
XSNotation >> systemId: anObject [

	systemId := anObject
]
