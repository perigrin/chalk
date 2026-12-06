my $x = "a"; sub c { $x .= "q"; "c" } my %t = (v => ($x =~ s/z/b/r), w => c()); print $t{v} // "u", "\n";
