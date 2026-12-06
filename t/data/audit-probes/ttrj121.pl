use strict; for my $n ([1, 2], {a => 3}, [4]) { my $c = eval { scalar(@$n) }; print $@ ? "died;" : "$c;" } print "\n";
