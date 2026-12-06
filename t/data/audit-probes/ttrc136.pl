my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } for my $e ($x =~ s/$w/b/r) { c(); print $e // "u", "\n" }
