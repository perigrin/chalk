my $x = "a\n"; sub c { $x = 9; "c" } my $t = [chomp($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
