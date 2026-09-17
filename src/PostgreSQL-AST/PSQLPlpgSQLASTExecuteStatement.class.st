Class {
	#name : #PSQLPlpgSQLASTExecuteStatement,
	#superclass : #PSQLPlpgSQLASTNode,
	#instVars : [ 'commandExpression', 'intoVariable', 'usingExpressions' ],
	#category : #'PostgreSQL-AST-PlpgSQL'
}

{ #category : #visiting }
PSQLPlpgSQLASTExecuteStatement >> acceptVisitor: aVisitor [
	^ aVisitor visitPSQLPlpgSQLASTExecuteStatement: self
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> commandExpression [
	^ commandExpression
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> commandExpression: anObject [
	commandExpression := anObject
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> intoVariable [
	^ intoVariable
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> intoVariable: anObject [
	intoVariable := anObject
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> usingExpressions [
	^ usingExpressions
]

{ #category : #accessing }
PSQLPlpgSQLASTExecuteStatement >> usingExpressions: anObject [
	usingExpressions := anObject
]
