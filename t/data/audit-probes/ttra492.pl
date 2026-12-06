my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (@$r, scalar(c())); print "@t\n";
