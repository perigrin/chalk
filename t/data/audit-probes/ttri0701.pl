use strict; sub f { } my $n = sub { 7 }; my $c = $n->method; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
