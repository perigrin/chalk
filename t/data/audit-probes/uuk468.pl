my $x = "ab"; my @o; for my $e (substr($x, 0, 1)) { $x = "zz"; push @o, $e // "u" } print "@o\n";
