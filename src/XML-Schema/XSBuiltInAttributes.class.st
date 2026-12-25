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
	add value: (XSName instance: 'type') value: (XSBuiltInTypes named: 'QName').
	add value: (XSName instance: 'nil') value: XSBuiltInTypes boolean.
	add value: (XSName instance: 'schemaLocation') value: (XSListType of: (XSBuiltInTypes named: 'anyURI')).
	add value: (XSName instance: 'noNamespaceSchemaLocation') value: (XSBuiltInTypes named: 'anyURI').
	space := (XSBuiltInTypes named: 'NCName') restrictedWith: { (XSPatternFacet value: { (XSRegex on: 'default|preserve') }) }.
	{
		('lang' -> (XSBuiltInTypes named: 'language')).
		('space' -> space).
		('base' -> (XSBuiltInTypes named: 'anyURI')).
		('id' -> (XSBuiltInTypes named: 'ID')) } do: [ :each |
		add value: (XSName namespace: XSName xmlNamespace localName: each key) value: each value ].
	^ result
]

{ #category : 'class initialization' }
XSBuiltInAttributes class >> reset [

	<script>
	attributes := nil
]
