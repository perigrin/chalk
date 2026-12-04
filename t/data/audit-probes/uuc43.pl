use feature 'state'; my @f = map { sub { state $n = 0; ++$n } } 1..2; print $f[0]->(), $f[0]->(), $f[1]->(), "\n";
