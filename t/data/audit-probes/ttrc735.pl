my $x = "a b"; sub c { $x = "z"; "c" } for my $e (split(/ /, $x)) { c(); print $e // "u", "\n" }
