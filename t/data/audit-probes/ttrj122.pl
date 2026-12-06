use strict; for my $n ({a => 1}, [1, 2], {b => 3}) { my $c = eval { join ",", sort keys %$n }; print $@ ? "died;" : "$c;" } print "\n";
