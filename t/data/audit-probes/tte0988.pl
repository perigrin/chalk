my $o = bless {v => 1}, "O"; sub O::v { $_[0]{v} } my %k = (p => $o->v, q => ($o->{v} = 9)); print join(",", map { $_ // "u" } map { $k{$_} } sort keys %k), "\n";
