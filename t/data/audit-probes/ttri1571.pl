use strict; sub f { } my $n = bless([1], "K"); local $n->{a} = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
