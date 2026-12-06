my $x = "a"; sub c { $x = "z"; "c" } for my $e (sprintf("%s", $x)) { c(); print $e // "u", "\n" }
