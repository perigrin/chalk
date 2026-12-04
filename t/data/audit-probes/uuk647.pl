my $x = 1; sub rx { $x } my $s = join ",", rx(), do { $x = 9; "d" }; print "$s\n";
