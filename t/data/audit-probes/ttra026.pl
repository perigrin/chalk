my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my ($p, @rest) = (@$r, c()); print "$p @rest\n";
