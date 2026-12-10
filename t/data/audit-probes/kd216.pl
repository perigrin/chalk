my $b = { d => 0 }; sub f { local $b->{d} = $b->{d} + 1; die "x\n" if $b->{d} > 2; f() } eval { f() }; print "$b->{d} $@";
