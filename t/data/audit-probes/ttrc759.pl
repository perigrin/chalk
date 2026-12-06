my $x = "a"; sub c { $x = "z"; "c" } for my $e (($x =~ /(a)/)[0]) { c(); print $e // "u", "\n" }
