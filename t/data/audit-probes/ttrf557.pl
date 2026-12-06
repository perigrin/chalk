my @x = (1, 2); for my $e (@x) { undef $x[0]; print $e // "u", "\n" }
