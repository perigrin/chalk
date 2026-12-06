use strict; sub f { } my $n = {a => 1}; my $c = $n->can("x"); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
