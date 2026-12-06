use strict; sub f { } my $n = undef; my $c = pop @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
