my $x = 1; sub lx :lvalue { $x } my $s = join ",", lx(), do { $x = 9; "d" }; print "$s\n";
