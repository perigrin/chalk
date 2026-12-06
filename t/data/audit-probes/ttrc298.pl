my $x = "a"; sub c { $x = 9; "c" } my %t = (v => (my $cp = $x), w => c()); print $t{v} // "u", "\n";
