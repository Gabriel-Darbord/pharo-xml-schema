"
I test the damages that the comparison with other programs uses.
"
Class {
	#name : 'XSDamageTest',
	#superclass : 'TestCase',
	#category : 'XML-Schema-Suite-Comparison',
	#package : 'XML-Schema-Suite',
	#tag : 'Comparison'
}

{ #category : 'running' }
XSDamageTest >> document [

	^ '<?xml version="1.0"?><!-- <no/> --><a xmlns="urn:a"><b x="1 > 0" y=''"''>text</b><c><d x = "2" /><d/></c><![CDATA[<e>]]></a>'
]

{ #category : 'tests' }
XSDamageTest >> testAttributes [

	| damage element |
	damage := XSDamage of: self document seed: 1.
	self assertEmpty: damage elements first attributes.
	element := damage elements second.
	self
		assert: (element attributes collect: [ :each | self document copyFrom: each third to: each last ] as: Array)
		equals: #( '1 > 0' '"' ).
	self assert: damage elements fourth attributes size equals: 1
]

{ #category : 'tests' }
XSDamageTest >> testChangesKeepTheDocumentWellFormed [

	1 to: 300 do: [ :each |
			| damage text |
			damage := XSDamage of: self document seed: each.
			text := damage damagedText.
			(#( 'removeCharacter' 'renameAttribute' 'addAttribute' 'copyValue' ) includes: damage description asString) ifFalse: [
				XMLDOMParser parse: text ] ]
]

{ #category : 'tests' }
XSDamageTest >> testElements [

	| damage |
	damage := XSDamage of: self document seed: 1.
	self assert: (damage elements collect: [ :each | each name ] as: Array) equals: #( 'a' 'b' 'c' 'd' 'd' ).
	self assert: damage elements second source equals: '<b x="1 > 0" y=''"''>text</b>'.
	self assert: damage elements third children size equals: 2
]

{ #category : 'tests' }
XSDamageTest >> testSameSeedMakesTheSameChange [
	"These documents must be the same on every version of Pharo."

	| texts |
	self assert: (XSDamage of: self document seed: 1) damagedText equals: (self document copyReplaceAll: '>text<' with: '>texttext<').
	self
		assert: (XSDamage of: self document seed: 2) damagedText
		equals: (self document copyReplaceAll: 'y=''"''' with: 'y=''TRUE''').
	texts := (1 to: 50) collect: [ :each | (XSDamage of: self document seed: each) damagedText ].
	self assert: texts asSet size > 20.
	self deny: (texts includes: self document)
]
