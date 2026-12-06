my $x = "a"; sub c { $x = 9; "c" } for my $e (substr($x, 0, 1)) { c(); print $e // "u", "\n" }
