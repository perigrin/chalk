my $x = "abc"; { no warnings; $x++ } my $y = "a1"; $y++; my $z = "Zz"; $z++; print "$x $y $z\n";
