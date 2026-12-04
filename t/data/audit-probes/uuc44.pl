use feature 'state'; sub c { state ($p, $q); $p++; $q += 2; "$p$q" } print c(), c(), "\n";
