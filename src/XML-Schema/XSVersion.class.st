"
I am a version of the standard XML Schema. My two subclasses have one instance each. A loader takes the version, and its schema and the validators of this schema keep it.
	XSSchema fromFile: 'order.xsd' asFileReference version: '1.1'
Without a version, the rules of 1.0 hold.
Where the two versions differ, the code asks me for a value or for the class that knows the rule. So the rules of 1.0 are not touched by those of 1.1.
"
Class {
	#name : 'XSVersion',
	#superclass : 'Object',
	#classInstVars : [
		'instance'
	],
	#category : 'XML-Schema-Schema',
	#package : 'XML-Schema',
	#tag : 'Schema'
}

{ #category : 'accessing' }
XSVersion class >> default [
	"The version when nobody names one."

	^ XSVersion10 instance
]

{ #category : 'accessing' }
XSVersion class >> instance [
	"The only instance of a subclass."

	^ instance ifNil: [ instance := self new ]
]

{ #category : 'accessing' }
XSVersion class >> named: aString [
	"Answer the version with this name, '1.0' or '1.1'."

	^ self versions
		  detect: [ :each | each name = aString ]
		  ifNone: [ Error signal: ('XML Schema has the versions 1.0 and 1.1, and not {1}' format: { aString }) ]
]

{ #category : 'accessing' }
XSVersion class >> versions [

	^ self subclasses collect: [ :each | each instance ]
]

{ #category : 'accessing' }
XSVersion >> name [

	^ self subclassResponsibility
]

{ #category : 'printing' }
XSVersion >> printOn: aStream [

	aStream << 'XML Schema ' << self name
]
