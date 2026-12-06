my $x = 1; sub c { $x = 9; "c" } for my $e ($x += 0) { c(); print $e // "u", "\n" }
