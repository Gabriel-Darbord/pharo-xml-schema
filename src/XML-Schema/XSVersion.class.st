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

{ #category : 'testing' }
XSVersion >> allowsLateHints [
	"Answer whether a document can name a schema for a namespace after the first element or attribute of it."

	^ false
]

{ #category : 'accessing' }
XSVersion >> builderClass [

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSVersion >> builtInAttributes [
	"The class that knows the attributes such as xsi:type and xml:lang."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSVersion >> builtInTypes [
	"The class that knows the built-in types."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSVersion >> elementAssessmentClass [
	"The class that checks one element of a document."

	^ self subclassResponsibility
]

{ #category : 'values' }
XSVersion >> fieldValueOf: aSimpleValue [
	"Answer what identity constraints compare for the value of a field."

	^ aSimpleValue
]

{ #category : 'accessing' }
XSVersion >> grammar [
	"The grammar of a schema document."

	^ self subclassResponsibility
]

{ #category : 'accessing' }
XSVersion >> name [

	^ self subclassResponsibility
]

{ #category : 'reading' }
XSVersion >> prepare: aNode ifInvalid: aBlock [
	"Remove the elements that are for other versions from the tree of a schema document. Only version 1.1 knows how to mark them."

	
]

{ #category : 'printing' }
XSVersion >> printOn: aStream [

	aStream << 'XML Schema ' << self name
]

{ #category : 'accessing' }
XSVersion >> regexClass [

	^ self subclassResponsibility
]
