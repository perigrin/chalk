my $x = "a"; sub c { $x = "z"; "c" } for my $e (uc $x) { c(); print $e // "u", "\n" }
