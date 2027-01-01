"
I represent a static CALL statement and its procedure invocation.
"
Class {
	#name : #PSQLPlpgSQLASTCall,
	#superclass : #PSQLPlpgSQLASTNode,
	#instVars : [
		'functionCall'
	],
	#category : #'PostgreSQL-AST-PlpgSQL'
}

{ #category : #visiting }
PSQLPlpgSQLASTCall >> acceptVisitor: aVisitor [
	^ aVisitor visitPSQLPlpgSQLASTCall: self
]

{ #category : #accessing }
PSQLPlpgSQLASTCall >> functionCall [
	^ functionCall
]

{ #category : #accessing }
PSQLPlpgSQLASTCall >> functionCall: anASTNode [
	functionCall := anASTNode
]

{ #category : #testing }
PSQLPlpgSQLASTCall >> isCall [
	^ true
]
