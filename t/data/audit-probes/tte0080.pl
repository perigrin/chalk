my $x = "ab"; sub c { chop($x); "c" } my @o; for my $e ($x, c()) { push @o, $e // "u" } print "@o\n";
