my @p = (1, 1); push @p, $p[-1] + $p[-2] while @p < 15; my @e = grep { !($_ & 1) } @p; my $s = 0; $s += $_ for @e; print "$p[-1] @e $s\n";
