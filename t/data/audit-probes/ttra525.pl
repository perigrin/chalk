my $r = [1, 2]; sub c { $_++ for @$r; "c" } my ($p, @rest) = (@$r, c()); print "$p @rest\n";
