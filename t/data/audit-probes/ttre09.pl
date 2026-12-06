use v5.38; use experimental 'class'; class P { method m { length(__CLASS__) } } class Qq :isa(P) { } say P->new->m, Qq->new->m;
