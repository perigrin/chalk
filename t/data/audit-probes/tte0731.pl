my $x = "ab"; sub c { $x = "CD"; "c" } my @l = grep { defined } lc($x), c(); print join(",", map { $_ // "u" } @l), "\n";
