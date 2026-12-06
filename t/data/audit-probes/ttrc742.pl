my $x = "a b"; sub c { $x = "z"; "c" } my %t = (v => split(/ /, $x), w => c()); print $t{v} // "u", "\n";
