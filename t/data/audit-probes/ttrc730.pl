my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => reverse($x), w => c()); print $t{v} // "u", "\n";
