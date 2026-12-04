our $x = 1; my @l = (${"x"}, $x = 9); print join(",", map { $_ // "u" } @l), "\n";
