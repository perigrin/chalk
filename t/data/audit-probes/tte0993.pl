my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } sub P::m { shift; join(",", map { $_ // "u" } @_) } print P->m($o->v, c()), "\n";
