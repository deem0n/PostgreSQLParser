"
I am the AST node for a PERFORM statements.
"
Class {
	#name : #PSQLPlpgSQLASTPerform,
	#superclass : #PSQLPlpgSQLASTNode,
	#instVars : [
		'code',
		'query'
	],
	#category : #'PostgreSQL-AST-PlpgSQL'
}

{ #category : #visiting }
PSQLPlpgSQLASTPerform >> acceptVisitor: aPSQLASTReflectiveVisitor [ 
	^ aPSQLASTReflectiveVisitor visitPSQLPlpgSQLASTPerform: self
]

{ #category : #accessing }
PSQLPlpgSQLASTPerform >> code [
	^ code
]

{ #category : #accessing }
PSQLPlpgSQLASTPerform >> code: anObject [
	code := anObject
]

{ #category : #testing }
PSQLPlpgSQLASTPerform >> isPerform [
	^ true
]

{ #category : #accessing }
PSQLPlpgSQLASTPerform >> query [
	^ query
]

{ #category : #accessing }
PSQLPlpgSQLASTPerform >> query: aQuery [
	query := aQuery
]
