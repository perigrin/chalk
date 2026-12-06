use strict; sub f { } my $n = "name"; f($$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
