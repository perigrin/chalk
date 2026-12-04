my $x = [1];  sub c { $x->[0] = 9; "c" } my @l = ($x->@*, c()); print join(",", map { $_ // "u" } @l), "\n";
