use strict; for my $n ([1, 2], {a => 3}, [4]) { my $c = eval { $n->[0] }; print $@ ? "died;" : "$c;" } print "\n";
