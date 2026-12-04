use feature 'refaliasing'; no warnings; my @a = (1, 2, 3); for \my @r ([1], [2]) { print scalar @r } print "\n";
