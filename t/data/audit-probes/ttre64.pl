use v5.38; use experimental 'class'; class P { method m { sprintf "%s-%s", __CLASS__, ref $self } } class Q :isa(P) { } say P->new->m, " ", Q->new->m;
