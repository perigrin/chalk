my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub P::g { shift; $o->{v} = 9; join(",", map { $_ // "u" } @_) } print P->g($o->v), "\n";
