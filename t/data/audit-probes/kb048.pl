our $g = 0; my $d = $ENV{CHALK_NO_SUCH} // 0; eval { $g = 1; $g = 10 / $d; $g = 3 }; print "$g\n";
