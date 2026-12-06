my %x = (k => 1); for my $e (values %x) { $x{k} = 9; print $e // "u", "\n" }
