use strict; sub f { } my $n = \"s"; f($n->[0]); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
