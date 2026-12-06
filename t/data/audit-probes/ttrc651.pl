my $x = "a"; sub c { $x = 9; "c" } for my $e (ref(\$x)) { c(); print $e // "u", "\n" }
