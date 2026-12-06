my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (@$r, (c() || 0)); print "@t\n";
