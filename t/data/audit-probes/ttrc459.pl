my %x = (k => 1); sub c { $x{k} = 9; "c" } for my $e (values %x) { c(); print $e // "u", "\n" }
