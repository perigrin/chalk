use feature 'refaliasing'; no warnings; my $x = 1; \my $y = \$x; $y = 5; print "$x\n";
