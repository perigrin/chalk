my $x = "ab"; sub c { $x = "CD"; "c" } my @o; for my $e (lc($x), c()) { push @o, $e // "u" } print "@o\n";
