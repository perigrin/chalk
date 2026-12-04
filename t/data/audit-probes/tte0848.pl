my $x = 1; my $cf = sub { $x }; sub P::g { shift; $x = 9; join(",", map { $_ // "u" } @_) } print P->g($cf->()), "\n";
