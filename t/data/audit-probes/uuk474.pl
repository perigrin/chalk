my $x = "ab"; my @o; for my $e (($x =~ /(a)/)) { $x = "zz"; push @o, $e // "u" } print "@o\n";
