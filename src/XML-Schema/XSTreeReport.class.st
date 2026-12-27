"
I am the result of the validation of a tree in memory. I know what was found out about each element of it.

	tree := XMLDOMParser parse: '<total>12.50</total>'.
	report := schema validateTree: tree.
	report valueOf: tree root
"
Class {
	#name : 'XSTreeReport',
	#superclass : 'XSReport',
	#instVars : [
		'assessments'
	],
	#category : 'XML-Schema-Validation',
	#package : 'XML-Schema',
	#tag : 'Validation'
}

{ #category : 'accessing' }
XSTreeReport >> alternativeOf: anElement [
	"Answer the type alternative that gave anElement its type, or nil when its declaration has none."

	^ (self assessmentOf: anElement) ifNotNil: [ :assessment | assessment alternative ]
]

{ #category : 'accessing' }
XSTreeReport >> assessmentOf: anElement [
	"Answer the XSElementAssessment of an element of the tree."

	^ assessments at: anElement
]

{ #category : 'accessing' }
XSTreeReport >> assessments: aDictionary [

	assessments := aDictionary
]

{ #category : 'accessing' }
XSTreeReport >> typeOf: anElement [
	"Answer the type that anElement was checked with, or nil when a wildcard let it in without a check."

	^ (self assessmentOf: anElement) type
]

{ #category : 'accessing' }
XSTreeReport >> valueOf: anElement [
	"Answer the value of an element with simple content as an object of Pharo, such as a number or a date. A default value of the schema counts too. Answer nil when there is no valid value."

	^ (self assessmentOf: anElement) asObject
]

{ #category : 'accessing' }
XSTreeReport >> valueOf: anElement attribute: aStringOrName [
	"Answer the value of an attribute of anElement as an object of Pharo, or nil."

	^ (self assessmentOf: anElement) valueOfAttribute: aStringOrName
]
