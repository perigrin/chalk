use strict; sub f { } my $n = sub { 7 }; f($n->{a}); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
