use v5.38; my $n = 0; my $r = eval { $n++; die "x\n" }; say $n, $@;
