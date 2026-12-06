my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => join("", $x), w => c()); print $t{v} // "u", "\n";
