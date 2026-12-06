my $x = "a"; sub c { $x = "zzz"; "c" } my %t = (v => length($x), w => c()); print $t{v} // "u", "\n";
