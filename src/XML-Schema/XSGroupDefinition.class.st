"
I give a name to a model group, so that several content models can refer to it.
"
Class {
	#name : 'XSGroupDefinition',
	#superclass : 'Object',
	#instVars : [
		'name',
		'group'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'accessing' }
XSGroupDefinition >> group [

	^ group
]

{ #category : 'accessing' }
XSGroupDefinition >> group: anObject [

	group := anObject
]

{ #category : 'testing' }
XSGroupDefinition >> isModelGroupDefinition [

	^ true
]

{ #category : 'accessing' }
XSGroupDefinition >> name [

	^ name
]

{ #category : 'accessing' }
XSGroupDefinition >> name: anObject [

	name := anObject
]

{ #category : 'printing' }
XSGroupDefinition >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		print: name;
		nextPut: $)
]

{ #category : 'checking' }
XSGroupDefinition >> problemAsRestrictionOf: aGroup [
	"Answer the problem that keeps my content from being a restriction of that of aGroup, or nil."

	^ XSRestrictionCheck new check: (XSParticle on: group) against: (XSParticle on: aGroup group)
]
