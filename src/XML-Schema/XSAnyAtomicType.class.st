"
I am the type anyAtomicType of XML Schema 1.1, from which all primitive types derive. I accept every string. A schema can use me for an element, but cannot restrict me.
"
Class {
	#name : 'XSAnyAtomicType',
	#superclass : 'XSAnySimpleType',
	#category : 'XML-Schema-Datatypes',
	#package : 'XML-Schema',
	#tag : 'Datatypes'
}

{ #category : 'accessing' }
XSAnyAtomicType >> baseType [

	^ baseType
]

{ #category : 'testing' }
XSAnyAtomicType >> isAnyAtomicType [

	^ true
]

{ #category : 'testing' }
XSAnyAtomicType >> isAnySimpleType [

	^ false
]

{ #category : 'testing' }
XSAnyAtomicType >> isAtomic [

	^ true
]

{ #category : 'accessing' }
XSAnyAtomicType >> variety [

	^ 'atomic'
]
