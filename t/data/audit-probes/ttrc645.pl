my $x = "a\n"; sub c { $x = 9; "c" } my $s = (chomp($x)) . c(); print "$s\n";
