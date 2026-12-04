use feature 'state'; sub c { state $n = do { print "i"; 3 }; $n++ } print c(), c(), "\n";
