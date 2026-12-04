my $r = [1, 2]; sub c { $r->[1] = 9; "c" } my @l = reverse(@$r, c()); print join(",", map { $_ // "u" } @l), "\n";
