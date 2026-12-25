"
I am the common superclass of the builders for simple and complex types. My builder finds other components and collects the problems.
"
Class {
	#name : 'XSTypeBuilder',
	#superclass : 'Object',
	#instVars : [
		'builder'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSTypeBuilder >> builder [

	^ builder
]

{ #category : 'accessing' }
XSTypeBuilder >> builder: anObject [

	builder := anObject
]

{ #category : 'building' }
XSTypeBuilder >> typeFrom: aNode named: anXSName [
	"Answer the type that aNode defines. An anonymous type has nil as its name."

	self subclassResponsibility
]
