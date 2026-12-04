my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } my @o; push @o, $o->v, ($o->{v} = 9); print join(",", map { $_ // "u" } @o), "\n";
