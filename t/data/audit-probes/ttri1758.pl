use strict; sub f { } my $n = qr/x/; my $c = $n->can("x"); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
