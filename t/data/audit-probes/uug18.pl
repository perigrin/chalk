use feature 'refaliasing', 'declared_refs'; no warnings; my $x = 1; my \$y = \$x; $y++; print "$x\n";
