use feature 'refaliasing'; no warnings; my %h = (a => 1); \my %g = \%h; $g{b} = 2; print join(",", sort keys %h), "\n";
