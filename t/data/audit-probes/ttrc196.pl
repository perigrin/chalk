my $x = "a"; my $k = 1; sub c { $x = 9; "c" } for my $e ($k ? $x : "d") { c(); print $e // "u", "\n" }
