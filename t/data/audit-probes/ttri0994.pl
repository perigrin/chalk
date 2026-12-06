use strict; sub f { } my $n = "name"; %$n = (a => 1); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
