my $x = 1; my $s = join ",", defined($x), do { undef $x; "d" }; print "$s\n";
