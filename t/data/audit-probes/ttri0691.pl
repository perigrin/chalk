use strict; sub f { } my $n = sub { 7 }; local $n->{a} = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
