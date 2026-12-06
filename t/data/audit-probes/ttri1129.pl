use strict; sub f { } my $n = 5; my $c = join(",", @$n); print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
