my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => ($x =~ /(a)/)[0], w => c()); print $t{v} // "u", "\n";
