my $x = "a"; sub c { $x .= "q"; "c" } for my $e (($x =~ s/z/b/r)) { c(); print $e // "u", "\n" }
