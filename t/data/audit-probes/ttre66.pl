use v5.38; use experimental 'class'; class P { method m { __CLASS__ =~ /Q/ ? "matchQ" : "no" } } class Q :isa(P) { } say P->new->m, Q->new->m;
