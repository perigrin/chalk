my @a = (0) x 3; if (@a > 2) { $a[1] = 5 } else { $a[1] = 6 } print "@a\n"; my @b = (1) x 2; my $t = @b ? "t" : "f"; print "$t\n"; my @c = ("x") x 2; print $_ for @c; print "\n";
