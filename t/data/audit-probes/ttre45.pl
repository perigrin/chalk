use v5.38; use experimental 'class'; class P { field $id = __CLASS__->next; my $n = 0; sub next { ++$n } method id { $id } } class Q :isa(P) { } say P->new->id, Q->new->id, P->new->id;
