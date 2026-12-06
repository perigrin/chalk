use feature 'state'; sub c { state $n; $n //= 100; $n++ } print c(), c(), "\n";
