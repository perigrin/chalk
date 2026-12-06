my $x = "a"; sub c { $x = "z"; "c" } for my $e (join("", $x)) { c(); print $e // "u", "\n" }
