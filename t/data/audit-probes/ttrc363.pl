my $x = "a"; sub c { $x = "zz"; "c" } for my $e (substr($x, 0)) { c(); print $e // "u", "\n" }
