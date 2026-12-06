my %x = (k => 1); for my $e (values %x) { delete $x{k}; $x{k} = 5; print $e // "u", " $x{k}\n" }
