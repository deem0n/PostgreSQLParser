"
I reuse SELECT syntax for a PL/pgSQL PERFORM query.
"
Class {
	#name : #PSQLPerformQueryGrammar,
	#superclass : #PSQLSelectQueryGrammar,
	#category : #'PostgreSQL-Parser-Grammars-PLpgSQL'
}

{ #category : #'select command' }
PSQLPerformQueryGrammar >> selectKeyword [
	^ kw perform
]
