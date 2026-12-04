my $x = 1; sub idl { @_ } sub g { $x = 9; join ",", map { $_ // "u" } @_ } print g(idl($x)), "\n";
