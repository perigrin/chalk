my $x = "a"; sub c { $x = 9; "c" } for my $e (do { 1; $x }) { c(); print $e // "u", "\n" }
