my $x = "abc"; sub c { $x = "xyz"; "c" } my @o; for my $e (substr($x, 0, 1), c()) { push @o, $e // "u" } print "@o\n";
