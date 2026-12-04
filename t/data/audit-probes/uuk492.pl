my $x = "ab"; my @o; for my $e (length($x)) { $x = "zzz"; push @o, $e // "u" } print "@o\n";
