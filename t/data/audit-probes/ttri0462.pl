use strict; sub f { } my $n = \"s"; $n->{a} = 1; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
