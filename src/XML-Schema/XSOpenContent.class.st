"
I am the open content of a complex type in version 1.1: a wildcard for elements that the content model does not name. My mode says where they can stand: interleave means everywhere, and suffix means after all others.

	type openContent mode.
"
Class {
	#name : 'XSOpenContent',
	#superclass : 'Object',
	#instVars : [
		'mode',
		'wildcard'
	],
	#category : 'XML-Schema-Components',
	#package : 'XML-Schema',
	#tag : 'Components'
}

{ #category : 'instance creation' }
XSOpenContent class >> mode: aString wildcard: aWildcard [

	^ self new
		  mode: aString;
		  wildcard: aWildcard;
		  yourself
]

{ #category : 'testing' }
XSOpenContent >> isSuffix [

	^ mode = 'suffix'
]

{ #category : 'accessing' }
XSOpenContent >> label [

	^ 'open content (' , mode , '), ' , wildcard label
]

{ #category : 'accessing' }
XSOpenContent >> mode [
	"One of interleave and suffix."

	^ mode
]

{ #category : 'accessing' }
XSOpenContent >> mode: aString [

	mode := aString
]

{ #category : 'printing' }
XSOpenContent >> printOn: aStream [

	super printOn: aStream.
	aStream << '(' << mode << ' ' << wildcard constraint label << ')'
]

{ #category : 'accessing' }
XSOpenContent >> wildcard [

	^ wildcard
]

{ #category : 'accessing' }
XSOpenContent >> wildcard: aWildcard [

	wildcard := aWildcard
]

{ #category : 'converting' }
XSOpenContent >> withWildcard: aWildcard [

	^ self copy
		  wildcard: aWildcard;
		  yourself
]
