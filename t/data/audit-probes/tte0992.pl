my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } my $f = sub { join(",", map { $_ // "u" } @_) }; print $f->($o->v, ($o->{v} = 9)), "\n";
