my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = (0); splice(@t, 1, 0, @{$o->{l}}, c()); print "@t\n";
