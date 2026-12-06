my @x = (1, 2); sub c { $x[0] = 9; "c" } for my $e (shift(@x)) { c(); print $e // "u", "\n" }
