my $x = "a"; sub c { $x = "zz"; "c" } my %t = (v => substr($x, 0), w => c()); print $t{v} // "u", "\n";
