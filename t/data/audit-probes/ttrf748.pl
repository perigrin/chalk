my $x = [1, 2]; for my $e ($x) { undef $x; print $e // "u", "\n" }
