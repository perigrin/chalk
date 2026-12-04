my $x = {a=>[1]};  my $s = join ",", map { $_ // "u" } $x->{a}[0], do { $x->{a}[0] = 9; "d" }; print "$s\n";
