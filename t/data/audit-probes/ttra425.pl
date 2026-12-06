my $x = 1; sub c { $x = 9; "c" } my ($p, @rest) = ($x, c()); print "$p @rest\n";
