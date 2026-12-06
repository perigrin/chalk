my $x = "a"; sub c { $x = 9; "c" } for my $e (local $_ = $x) { c(); print $e // "u", "\n" }
