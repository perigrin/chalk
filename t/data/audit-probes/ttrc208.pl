my $x = "a"; sub c { $x = 9; "c" } for my $e (do { $x }) { c(); print $e // "u", "\n" }
