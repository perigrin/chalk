my $x = {a=>1};  my $s = join ",", map { $_ // "u" } values(%$x), do { $x->{a} = 9; "d" }; print "$s\n";
