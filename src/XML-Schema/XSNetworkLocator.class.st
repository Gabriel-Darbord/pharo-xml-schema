"
I fetch documents with http and https. A program has to ask for me, since a schema or a document could name any address.

Join me to other locators with XSLocatorChain, so that known schemas come from files.
"
Class {
	#name : 'XSNetworkLocator',
	#superclass : 'XSLocator',
	#instVars : [
		'timeout'
	],
	#category : 'XML-Schema-Reading',
	#package : 'XML-Schema',
	#tag : 'Reading'
}

{ #category : 'locating' }
XSNetworkLocator >> contentsAt: aString namespace: aNamespace [
	"The client takes only the characters of a strict URI."

	| uri client |
	uri := XSUri from: aString.
	(#( 'http' 'https' ) includes: uri scheme) ifFalse: [ ^ nil ].
	client := ZnClient new
		          timeout: timeout;
		          enforceHttpSuccess: true;
		          beBinary;
		          yourself.
	^ [
		  [ client get: uri normalized asString ]
			  on: Error
			  do: [ nil ] ] ensure: [ client close ]
]

{ #category : 'initialization' }
XSNetworkLocator >> initialize [

	super initialize.
	timeout := 30
]

{ #category : 'accessing' }
XSNetworkLocator >> timeout: anInteger [
	"Set how many seconds I wait for an answer."

	timeout := anInteger
]
