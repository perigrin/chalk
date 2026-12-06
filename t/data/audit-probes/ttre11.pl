use v5.38; use experimental 'class'; class P { method m { join ",", map { __CLASS__ . $_ } 1, 2 } } class Q :isa(P) { } say P->new->m, "|", Q->new->m;
