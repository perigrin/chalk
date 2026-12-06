my @x = (1, 2); sub c { $x[1] = 9; "c" } for my $e ($x[$#x]) { c(); print $e // "u", "\n" }
