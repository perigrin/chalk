my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } sub c { $o->{v} = 9; "c" } sub r { return ($o->v, c()) } print join(",", map { $_ // "u" } r()), "\n";
