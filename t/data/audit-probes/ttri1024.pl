use strict; sub f { } my $n = "name"; my $c = defined $$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
