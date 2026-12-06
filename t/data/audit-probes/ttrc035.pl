my $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x =~ s/a/b/r =~ s/y/c/r, w => c()); print $t{v} // "u", "\n";
