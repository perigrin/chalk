my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } print join(",", map { $_ // "u" } ($o->v, c())[0, 1]), "\n";
