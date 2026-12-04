our $x = 1; sub c { $x = 9; "c" } my @l = [$main::x, c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
