my $x = "ab"; my @o; for my $e (($x =~ /(a)/)[0]) { $x = "zz"; push @o, $e // "u" } print "@o\n";
