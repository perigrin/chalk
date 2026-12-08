my $d = $ENV{CHALK_NO_SUCH} // 0; my $x = 10; eval { $x /= $d }; print "$x\n";
