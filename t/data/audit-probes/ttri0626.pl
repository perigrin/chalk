use strict; sub f { } my $n = sub { 7 }; f(@$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
