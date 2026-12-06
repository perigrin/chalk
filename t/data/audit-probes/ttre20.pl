use v5.38; use experimental 'class'; class P { field @l = (__CLASS__, 1); method c { "@l" } } class Q :isa(P) { } say P->new->c, "|", Q->new->c;
