my $x = 1; sub id { $_[0] } my $s = join ",", id($x), do { $x = 9; "d" }; print "$s\n";
