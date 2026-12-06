my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => sprintf("%s", $x), w => c()); print $t{v} // "u", "\n";
