my $x = "ab"; sub P::g { shift; $x =~ s/a/Q/; join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
