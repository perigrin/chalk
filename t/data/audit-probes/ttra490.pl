my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = do { @$r, c() }; print "@t\n";
