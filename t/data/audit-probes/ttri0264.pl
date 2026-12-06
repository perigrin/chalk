use strict; sub f { } my $n = [1, 2]; my @c = grep { 1 } @$n; print "alive ", ref($n) || (defined $n ? "plain" : "undef"), "\n";
