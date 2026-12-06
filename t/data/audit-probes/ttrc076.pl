my @x = ("a"); sub c { $x[0] = 9; "c" } for my $e ($x[0] =~ s/z/b/r) { c(); print $e // "u", "\n" }
