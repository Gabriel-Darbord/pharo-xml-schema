"
I leave out the elements of a schema document that are not meant for version 1.1, as their attributes vc:minVersion, vc:maxVersion, vc:typeAvailable, vc:facetAvailable and the like say. This happens before any other rule reads the document.
	XSConditionalInclusion new applyTo: (XSNodeReader read: aString) ifInvalid: [ :node :reason | ... ]
"
Class {
	#name : 'XSConditionalInclusion',
	#superclass : 'Object',
	#instVars : [
		'problemBlock'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'accessing' }
XSConditionalInclusion class >> versioningNamespace [

	^ 'http://www.w3.org/2007/XMLSchema-versioning'
]

{ #category : 'applying' }
XSConditionalInclusion >> applyTo: aNode ifInvalid: aBlock [
	"Remove what is not for version 1.1 from the tree of aNode, the root of a schema document. Evaluate aBlock with the element and the reason for each attribute that is wrong."

	problemBlock := aBlock.
	(self keeps: aNode) ifTrue: [ ^ self pruneIn: aNode ].
	aNode children: OrderedCollection new.
	aNode attributes: (aNode attributes associations select: [ :each | each key = 'targetNamespace' ]) asDictionary
]

{ #category : 'reading' }
XSConditionalInclusion >> decimalFrom: aString at: aNode [

	^ (XSBuiltInTypes11 decimal typedValueFrom: aString in: nil ifInvalid: [ :rule :reason |
			   problemBlock value: aNode value: reason.
			   ^ self version ]) value
]

{ #category : 'testing' }
XSConditionalInclusion >> keeps: aNode [

	| names |
	names := aNode foreignAttributes keys select: [ :each | each namespace = self class versioningNamespace ].
	^ names allSatisfy: [ :each | self keeps: aNode with: each localName valued: (aNode foreignAttributes at: each) ]
]

{ #category : 'testing' }
XSConditionalInclusion >> keeps: aNode with: aName valued: aString [
	"Answer what the attribute aName says. An attribute that the standard does not know says nothing."

	aName = 'minVersion' ifTrue: [ ^ (self decimalFrom: aString at: aNode) <= self version ].
	aName = 'maxVersion' ifTrue: [ ^ self version < (self decimalFrom: aString at: aNode) ].
	aName = 'typeAvailable' ifTrue: [ ^ (self namesFrom: aString at: aNode) allSatisfy: [ :each | self knowsType: each ] ].
	aName = 'typeUnavailable' ifTrue: [ ^ ((self namesFrom: aString at: aNode) allSatisfy: [ :each | self knowsType: each ]) not ].
	aName = 'facetAvailable' ifTrue: [ ^ (self namesFrom: aString at: aNode) allSatisfy: [ :each | self knowsFacet: each ] ].
	aName = 'facetUnavailable' ifTrue: [ ^ ((self namesFrom: aString at: aNode) allSatisfy: [ :each | self knowsFacet: each ]) not ].
	^ true
]

{ #category : 'testing' }
XSConditionalInclusion >> knowsFacet: anXSName [

	^ anXSName namespace = XSName schemaNamespace and: [ (XSFacet named: anXSName localName) isNotNil ]
]

{ #category : 'testing' }
XSConditionalInclusion >> knowsType: anXSName [

	^ XSBuiltInTypes11 defines: anXSName
]

{ #category : 'reading' }
XSConditionalInclusion >> namesFrom: aString at: aNode [

	^ ((XSListType of: (XSBuiltInTypes11 named: 'QName') under: XSBuiltInTypes11 anySimpleType)
		   typedValueFrom: aString
		   in: aNode context
		   ifInvalid: [ :rule :reason |
				   problemBlock value: aNode value: reason.
				   ^ #(  ) ]) value
]

{ #category : 'private' }
XSConditionalInclusion >> pruneIn: aNode [

	aNode children: (aNode children select: [ :each | self keeps: each ]).
	aNode children do: [ :each | self pruneIn: each ]
]

{ #category : 'private' }
XSConditionalInclusion >> version [

	^ 11 / 10
]
