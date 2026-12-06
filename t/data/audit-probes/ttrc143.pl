my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } my %t = (v => $x =~ s/$w/b/r, w => c()); print $t{v} // "u", "\n";
