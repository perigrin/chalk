use feature 'refaliasing'; no warnings; my @a = (1, 2); \my @b = \@a; push @b, 3; print "@a\n";
