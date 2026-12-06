use strict; for my $n ([1, 2], {a => 3}) { my @c = eval { @$n[0, 1] }; print $@ ? "died;" : "@c;" } print "\n";
