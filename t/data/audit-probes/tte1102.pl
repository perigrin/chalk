my $x = "a"; sub c { $x x= 2; "c" } my @l = map { $$_ } \($x, c()); print join(",", map { $_ // "u" } @l), "\n";
