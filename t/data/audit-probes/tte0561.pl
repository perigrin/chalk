my $x = 1; sub c { $x = 9; "c" } my @l = grep { defined } scalar($x), c(); print join(",", map { $_ // "u" } @l), "\n";
