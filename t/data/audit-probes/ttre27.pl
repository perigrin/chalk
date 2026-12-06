use v5.38; use experimental 'class'; class P { method n { __CLASS__ } } class Q :isa(P) { } my @o = (P->new, Q->new, P->new); say join ",", map { $_->n } @o;
