use strict; sub f { } my $n = [1, 2]; my $c = $n->isa("K"); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
