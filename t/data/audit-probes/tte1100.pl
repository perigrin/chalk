my $x = "a"; sub c { $x x= 2; "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
