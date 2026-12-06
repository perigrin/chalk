my $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x =~ tr/z/b/r, w => c()); print $t{v} // "u", "\n";
