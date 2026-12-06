use strict; sub f { } my $n = sub { 7 }; my $c = exists $n->[0]; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
