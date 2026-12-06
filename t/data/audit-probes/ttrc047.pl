my $x = "a"; sub c { $x = 9; "c" } my %t = (v => $x =~ s/z/b/gr, w => c()); print $t{v} // "u", "\n";
