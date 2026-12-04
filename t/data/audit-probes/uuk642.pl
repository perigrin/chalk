my $x = 1; sub idl { @_ } my @o; for my $e (idl($x)) { $x = 9; push @o, $e // "u" } print "@o\n";
