my $x = "a\n"; for my $e ($x) { chomp $x; print $e // "u", "\n" }
