use v5.38; use experimental 'class'; class P { method clone { __CLASS__->new } method k { ref $self } } class Q :isa(P) { } say Q->new->clone->k, P->new->clone->k;
