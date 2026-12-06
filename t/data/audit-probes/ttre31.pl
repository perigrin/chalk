use v5.38; use experimental 'class'; class P { method n { __CLASS__ } } class Q :isa(P) { } for my $c ("P", "Q") { say $c->new->n }
