our $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x =~ s/z/b/r, w => c()); print $t{v} // "u", "\n";
