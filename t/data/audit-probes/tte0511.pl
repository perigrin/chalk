my $x = 1; my $z; sub c { $x = 9; "c" } my @l = [($z // $x), c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
