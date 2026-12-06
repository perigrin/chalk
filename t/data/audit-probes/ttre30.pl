use v5.38; use experimental 'class'; class P { method n { __CLASS__ } } class Q :isa(P) { } my $o = rand() < 2 ? Q->new : P->new; say $o->n;
