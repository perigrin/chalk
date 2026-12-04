use feature 'state'; sub c { state $n = 0; return ++$n } print c(), c(), c(), "\n";
