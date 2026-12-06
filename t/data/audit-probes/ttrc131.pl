my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } my %t = (v => $x =~ s/$p/b/r, w => c()); print $t{v} // "u", "\n";
