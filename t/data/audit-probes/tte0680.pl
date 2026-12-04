my $x = "abc"; sub c { $x = "xyz"; "c" } my @l = grep { defined } substr($x, 0, 1), c(); print join(",", map { $_ // "u" } @l), "\n";
