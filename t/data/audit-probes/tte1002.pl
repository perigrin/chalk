my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } my $g = sub { $o->{v} = 9; join(",", map { $_ // "u" } @_) }; print $g->($o->v), "\n";
