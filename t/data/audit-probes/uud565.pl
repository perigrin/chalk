our $x = 1; my @l = ($main::x, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
