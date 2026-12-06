my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } for my $e ($x =~ s/$p/b/r) { c(); print $e // "u", "\n" }
