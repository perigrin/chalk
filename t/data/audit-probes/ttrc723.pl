my $x = "a"; sub c { $x = "z"; "c" } for my $e (reverse($x)) { c(); print $e // "u", "\n" }
