use feature 'state'; sub c { my $x = shift; state $first = $x; $first } print c(1), c(2), "\n";
