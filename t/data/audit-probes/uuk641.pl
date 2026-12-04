my $x = 1; sub idl { @_ } my $s = join ",", idl($x), do { $x = 9; "d" }; print "$s\n";
