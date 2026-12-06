my $o = {l => [1, 2]}; sub c { $o->{l}[1] = 9; "c" } my @t = do { @{$o->{l}}, c() }; print "@t\n";
