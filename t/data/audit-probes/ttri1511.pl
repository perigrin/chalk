use strict; sub f { } my $n = bless([1], "K"); f(%$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
