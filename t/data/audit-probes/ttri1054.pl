use strict; sub f { } my $n = "name"; my $c = $n->can("x"); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
