my %x = (k => 1); for my $e ($x{k}) { $_++ for values %x; print $e // "u", "\n" }
