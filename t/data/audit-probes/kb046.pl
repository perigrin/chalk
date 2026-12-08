my $d = $ENV{CHALK_NO_SUCH} // 0; my @a; eval { push @a, 1; my $q = 1 % $d; push @a, 2 }; print "@a\n";
