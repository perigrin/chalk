my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } print $x =~ s/$w/b/r, c(), "\n";
