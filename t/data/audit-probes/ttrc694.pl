my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => uc $x, w => c()); print $t{v} // "u", "\n";
