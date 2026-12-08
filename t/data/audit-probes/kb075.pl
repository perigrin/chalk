my $n = 0; my $r = eval { $n++; eval { $n += 10; die "i\n" }; $n += 100; $n }; print "$r $n\n";
