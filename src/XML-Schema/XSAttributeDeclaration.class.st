"
I declare an attribute. My type is always a simple type.
"
Class {
	#name : 'XSAttributeDeclaration',
	#superclass : 'XSDeclaration',
	#instVars : [
		'isInheritable'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'initialization' }
XSAttributeDeclaration >> initialize [

	super initialize.
	isInheritable := false
]

{ #category : 'accessing' }
XSAttributeDeclaration >> isInheritable [
	"Answer whether the type alternatives of the elements in mine can see my value. Only version 1.1 has them."

	^ isInheritable
]

{ #category : 'accessing' }
XSAttributeDeclaration >> isInheritable: aBoolean [

	isInheritable := aBoolean
]
