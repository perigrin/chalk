my @x = ("a"); sub c { $x[0] = 9; "c" } my %t = (v => $x[0] =~ s/z/b/r, w => c()); print $t{v} // "u", "\n";
