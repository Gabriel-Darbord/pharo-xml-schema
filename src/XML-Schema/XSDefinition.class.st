"
I connect the name of a global component with the element of the schema document that defines it, and with the component once it is built.

When I am part of a redefine, my original is the definition that I replace.
"
Class {
	#name : 'XSDefinition',
	#superclass : 'Object',
	#instVars : [
		'kind',
		'name',
		'node',
		'document',
		'original',
		'component',
		'isBuilding'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSDefinition >> component [

	^ component
]

{ #category : 'accessing' }
XSDefinition >> component: anObject [

	component := anObject
]

{ #category : 'accessing' }
XSDefinition >> document [

	^ document
]

{ #category : 'accessing' }
XSDefinition >> document: anObject [

	document := anObject
]

{ #category : 'initialization' }
XSDefinition >> initialize [

	super initialize.
	isBuilding := false
]

{ #category : 'accessing' }
XSDefinition >> isBuilding [

	^ isBuilding
]

{ #category : 'accessing' }
XSDefinition >> isBuilding: anObject [

	isBuilding := anObject
]

{ #category : 'accessing' }
XSDefinition >> kind [

	^ kind
]

{ #category : 'accessing' }
XSDefinition >> kind: anObject [

	kind := anObject
]

{ #category : 'accessing' }
XSDefinition >> name [

	^ name
]

{ #category : 'accessing' }
XSDefinition >> name: anObject [

	name := anObject
]

{ #category : 'accessing' }
XSDefinition >> node [

	^ node
]

{ #category : 'accessing' }
XSDefinition >> node: anObject [

	node := anObject
]

{ #category : 'accessing' }
XSDefinition >> original [

	^ original
]

{ #category : 'accessing' }
XSDefinition >> original: anObject [

	original := anObject
]

{ #category : 'printing' }
XSDefinition >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: kind;
		space;
		print: name;
		nextPut: $)
]
