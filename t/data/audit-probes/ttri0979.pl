use strict; sub f { } my $n = "name"; f(@$n[0]); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
