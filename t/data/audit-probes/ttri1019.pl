use strict; sub f { } my $n = "name"; if (%$n) { }; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
