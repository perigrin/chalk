my $d = $ENV{CHALK_NO_SUCH} // 0; my $x = 5; eval { $x = 7; my $q = 1 / $d; $x = 9 }; print "$x\n";
