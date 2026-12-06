use feature 'state'; sub c { state @l; push @l, $_[0]; scalar @l } c($_) for 1 .. 3; print c(0), "\n";
