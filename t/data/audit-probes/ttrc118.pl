my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } my $s = ($$rx =~ s/z/b/r) . c(); print "$s\n";
