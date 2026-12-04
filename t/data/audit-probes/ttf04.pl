my $x = "a"; sub c { $x = 9; "c" } my $s = join ",", $x =~ s/a/b/r, c(); print "$s$x\n";
