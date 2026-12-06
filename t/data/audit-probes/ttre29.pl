use v5.38; use experimental 'class'; class P { method n { __CLASS__ } } class Q :isa(P) { } my $o = Q->new; say $o->can("n")->($o);
