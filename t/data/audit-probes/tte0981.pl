my $x = "a1"; sub c { $x = "b2"; "c" } my @o; for my $e (($x =~ /(\d)/), c()) { push @o, $e // "u" } print "@o\n";
