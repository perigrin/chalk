my $x = "a"; sub c { $x = 9; "c" } for my $e ($x || "d") { c(); print $e // "u", "\n" }
