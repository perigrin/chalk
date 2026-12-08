our $v = 1; my $r = eval { local $v = 2; $v * 3 }; print "$v $r\n";
