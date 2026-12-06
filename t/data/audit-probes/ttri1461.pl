use strict; sub f { } my $n = bless([1], "K"); my $c = exists $n->[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
