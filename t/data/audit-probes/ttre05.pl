use v5.38; use experimental 'class'; class P { method m { my @l = (__CLASS__, __PACKAGE__); "@l" } } class Q :isa(P) { } say P->new->m, "|", Q->new->m;
