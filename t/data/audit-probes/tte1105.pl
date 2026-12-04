my $x = "a"; sub c { $x x= 2; "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
