use feature 'state'; sub c { state $init = do { print "init;"; 5 }; $init++ } print c(), c(), "\n";
