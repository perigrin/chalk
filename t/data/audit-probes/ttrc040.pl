my $x = "a"; sub c { $x = 9; "c" } for my $e ($x =~ s/z/b/gr) { c(); print $e // "u", "\n" }
