my $x = "ab"; sub P::g { shift; chop($x); join(",", map { $_ // "u" } @_) } print P->g($x), "\n";
