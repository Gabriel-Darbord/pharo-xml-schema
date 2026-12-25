"
I test the automaton of content models, and that large counts cost nothing.
"
Class {
	#name : 'XSContentModelTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Tests-Validation',
	#package : 'XML-Schema-Tests',
	#tag : 'Validation'
}

{ #category : 'running' }
XSContentModelTest >> does: aModel accept: aCollection [

	| state |
	state := aModel start.
	aCollection do: [ :each | state := ((state stepFor: (XSName localName: each)) ifNil: [ ^ false ]) state ].
	^ state isComplete
]

{ #category : 'running' }
XSContentModelTest >> modelOf: aString [

	^ ((XSSchema fromString: (String streamContents: [ :stream |
				     stream << '<xs:schema xmlns:xs="http://www.w3.org/2001/XMLSchema"><xs:complexType name="t">' << aString
				     << '</xs:complexType></xs:schema>' ])) typeNamed: 't') contentModel
]

{ #category : 'tests' }
XSContentModelTest >> testCounts [

	| model |
	model := self modelOf:
		         '<xs:sequence minOccurs="2" maxOccurs="3"><xs:element name="a" minOccurs="0" maxOccurs="2"/><xs:element name="b"/></xs:sequence>'.
	self assert: (self does: model accept: #( 'b' 'b' )).
	self assert: (self does: model accept: #( 'a' 'a' 'b' 'b' 'a' 'b' )).
	self deny: (self does: model accept: #( 'a' 'b' )).
	self deny: (self does: model accept: #( 'a' 'a' 'a' 'b' 'b' )).
	self deny: (self does: model accept: #( 'b' 'b' 'b' 'b' ))
]

{ #category : 'tests' }
XSContentModelTest >> testExpected [

	| model |
	model := self modelOf:
		         '<xs:sequence><xs:element name="a" minOccurs="0"/><xs:choice><xs:element name="b"/><xs:element name="c"/></xs:choice></xs:sequence>'.
	self assert: (model start expected collect: [ :each | each term name localName ]) sorted asArray equals: #( 'a' 'b' 'c' )
]

{ #category : 'tests' }
XSContentModelTest >> testLargeCountIsExact [

	| model |
	model := self modelOf: '<xs:sequence><xs:element name="a" minOccurs="3000" maxOccurs="4000"/></xs:sequence>'.
	self deny: (self does: model accept: (Array new: 2999 withAll: 'a')).
	self assert: (self does: model accept: (Array new: 3000 withAll: 'a')).
	self assert: (self does: model accept: (Array new: 4000 withAll: 'a')).
	self deny: (self does: model accept: (Array new: 4001 withAll: 'a'))
]

{ #category : 'tests' }
XSContentModelTest >> testLargeCountKeepsFewStates [
	"A schema with a count of a thousand million is read at once, and a document with many elements does not fill the memory."

	| model |
	model := self modelOf:
		         '<xs:sequence maxOccurs="1000000000"><xs:element name="a" maxOccurs="1000000000"/><xs:element name="b" minOccurs="0"/></xs:sequence>'.
	self assert: (self does: model accept: (Array new: 10000 withAll: 'a')).
	self assert: (model instVarNamed: 'states') size <= model stateLimit
]

{ #category : 'tests' }
XSContentModelTest >> testStepOverMissing [

	| model |
	model := self modelOf: '<xs:sequence><xs:element name="a"/><xs:element name="b"/><xs:element name="c"/></xs:sequence>'.
	self assert: (model start stepOverMissingFor: (XSName localName: 'c')) state isComplete.
	self assert: (model start stepOverMissingFor: (XSName localName: 'x')) isNil
]
