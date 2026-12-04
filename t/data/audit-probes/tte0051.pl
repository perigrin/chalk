my $x = 1; sub c { $x .= "z"; "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
