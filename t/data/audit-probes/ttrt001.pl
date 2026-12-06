my %x = (k => 1); for my $e (values %x) { delete $x{k}; print $e // "u", "\n" }
