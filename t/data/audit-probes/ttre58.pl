use v5.38; use experimental 'class'; class P { method m { my $c = __CLASS__; $c->new } } class Q :isa(P) { } say ref(P->new->m), ref(Q->new->m);
