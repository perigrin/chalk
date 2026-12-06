use v5.38; use experimental 'class'; my @log; class P { ADJUST { push @log, ref($self) } } class Q :isa(P) { } P->new; Q->new; say "@log";
