use feature 'refaliasing'; no warnings; my @a = (1, 2); my ($x, $y); (\$x, \$y) = \(@a); $x = 9; print "@a\n";
