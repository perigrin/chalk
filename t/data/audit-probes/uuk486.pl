my $x = "ab"; my @o; for my $e (split(//, $x)) { $x = "zz"; push @o, $e // "u" } print "@o\n";
