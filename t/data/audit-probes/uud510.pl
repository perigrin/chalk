my $x = [1];  my $s = join ",", map { $_ // "u" } $x->@*, do { $x->[0] = 9; "d" }; print "$s\n";
