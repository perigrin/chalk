my $r = eval { die "boom\n"; 1 }; print defined($r) ? 'def' : 'undef', " $@";
