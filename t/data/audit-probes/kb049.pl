my $d = $ENV{CHALK_NO_SUCH} // 0; my %h; eval { $h{a} = 1; $h{b} = 1 / $d }; print join(',', sort keys %h), "\n";
