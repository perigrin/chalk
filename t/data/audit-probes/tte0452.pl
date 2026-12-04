my $d = {a => [1]}; sub c { $d->{a}[0] = 9; "c" } my @l = reverse($d->{a}[0], c()); print join(",", map { $_ // "u" } @l), "\n";
