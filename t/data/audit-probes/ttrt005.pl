my %x = (k => 1); for my $e ($x{k}) { delete $x{k}; print $e // "u", "\n" }
