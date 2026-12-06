my $x = "a"; sub c { $x = 9; "c" } for my $e (eval { $x }) { c(); print $e // "u", "\n" }
