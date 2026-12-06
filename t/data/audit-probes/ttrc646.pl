my $x = "a\n"; sub c { $x = 9; "c" } my %t = (v => chomp($x), w => c()); print $t{v} // "u", "\n";
