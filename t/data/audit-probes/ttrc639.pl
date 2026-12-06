my $x = "a\n"; sub c { $x = 9; "c" } for my $e (chomp($x)) { c(); print $e // "u", "\n" }
