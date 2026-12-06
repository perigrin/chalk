my $x = sub { 1 }; sub c { $x = sub { 9 }; "c" } my @l = ($x->(), c()); print join(",", map { $_ // "u" } @l), "\n";
