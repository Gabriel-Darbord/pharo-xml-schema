"
I know the attributes that every schema has: those of the namespace xsi, and those of the namespace xml for documents that import it without a location.

	XSBuiltInAttributes named: (XSName namespace: XSName xmlNamespace localName: 'lang')
"
Class {
	#name : 'XSBuiltInAttributes',
	#superclass : 'Object',
	#classInstVars : [
		'attributes'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'private' }
XSBuiltInAttributes class >> builtInTypes [

	^ XSBuiltInTypes
]

{ #category : 'testing' }
XSBuiltInAttributes class >> isInstanceAttribute: anXSName [
	"Answer whether this is one of the four attributes that every element may have, such as xsi:type."

	^ anXSName namespace = XSName instanceNamespace and: [ (self named: anXSName) isNotNil ]
]

{ #category : 'accessing' }
XSBuiltInAttributes class >> named: anXSName [
	"Answer the declaration, or nil."

	^ (attributes ifNil: [ attributes := self newAttributes ]) at: anXSName ifAbsent: [ nil ]
]

{ #category : 'initialization' }
XSBuiltInAttributes class >> newAttributes [

	| result space add |
	result := Dictionary new.
	add := [ :attributeName :type |
		       result at: attributeName put: (XSAttributeDeclaration new
				        name: attributeName;
				        type: type;
				        isGlobal: true;
				        yourself) ].
	add value: (XSName instance: 'type') value: (self builtInTypes named: 'QName').
	add value: (XSName instance: 'nil') value: self builtInTypes boolean.
	add value: (XSName instance: 'schemaLocation') value: (XSListType of: (self builtInTypes named: 'anyURI')).
	add value: (XSName instance: 'noNamespaceSchemaLocation') value: (self builtInTypes named: 'anyURI').
	space := (self builtInTypes named: 'NCName') restrictedWith:
		         { (XSPatternFacet value: { (self regexClass on: 'default|preserve') }) }.
	{
		('lang' -> (self builtInTypes named: 'language')).
		('space' -> space).
		('base' -> (self builtInTypes named: 'anyURI')).
		('id' -> (self builtInTypes named: 'ID')) } do: [ :each |
		add value: (XSName namespace: XSName xmlNamespace localName: each key) value: each value ].
	^ result
]

{ #category : 'private' }
XSBuiltInAttributes class >> regexClass [

	^ XSRegex
]

{ #category : 'class initialization' }
XSBuiltInAttributes class >> reset [

	<script>
	attributes := nil
]
