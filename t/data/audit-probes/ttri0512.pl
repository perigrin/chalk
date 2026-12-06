use strict; sub f { } my $n = \"s"; local $n->[0] = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
