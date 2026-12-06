my $x = "a"; sub c { $x = "z"; "c" } my %t = (v => $x =~ /(a)/, w => c()); print $t{v} // "u", "\n";
