my $x = "a"; sub rv { return $x } sub c { $x = 9; "c" } for my $e (rv()) { c(); print $e // "u", "\n" }
