my @x = (1, 2); sub c { push @x, 3; "c" } for my $e ($x[-1]) { c(); print $e // "u", "\n" }
