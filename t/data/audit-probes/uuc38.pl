use feature 'state'; sub c { state $n = 10; $n += shift; $n } print c(1), c(2), "\n";
