use feature 'state'; sub c { state $n; $n //= 7; $n++ } print c(), c(), "\n";
