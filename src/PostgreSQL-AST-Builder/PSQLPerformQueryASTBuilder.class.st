"
I build a structured SELECT-shaped AST for PERFORM without rewriting source positions.
"
Class {
	#name : #PSQLPerformQueryASTBuilder,
	#superclass : #PSQLSelectQueryASTBuilder,
	#category : #'PostgreSQL-AST-Builder-PLpgSQL'
}

{ #category : #'select command' }
PSQLPerformQueryASTBuilder >> selectKeyword [
	^ kw perform
]
