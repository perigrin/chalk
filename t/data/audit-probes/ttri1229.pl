use strict; sub f { } my $n = 5; my $c = $n->method; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
