use strict; sub f { } my $n = "name"; my $c = @$n ? 1 : 0; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
