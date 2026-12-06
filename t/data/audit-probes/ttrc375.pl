my @x = (1, 2); sub c { push @x, 3; "c" } for my $e ($#x) { c(); print $e // "u", "\n" }
